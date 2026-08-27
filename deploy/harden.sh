#!/usr/bin/env bash
#
# CD-07 — first-hour hardening for the Contabo box. Ubuntu 24.04 LTS.
# Also step 2 of the rebuild path in SERVER-RUNBOOK §6, which is why this is a
# file in the repo rather than a paste in a chat window.
#
# READ THIS BEFORE RUNNING IT. It runs as root and changes how you log in.
# Piping a hardening script from the internet straight into a root shell is the
# exact habit this script exists to protect you from.
#
# Deliberately staged in two parts:
#
#   stage1  creates the user, installs your key, firewall, fail2ban, updates.
#           Password login still works. You cannot be locked out.
#   stage2  disables password auth and root login. Run ONLY after you have
#           opened a SECOND terminal and confirmed key login works.
#
# Usage, on the box, as root:
#     bash harden.sh stage1 <username> "<your-ssh-public-key>"
#     # ... open a second terminal, ssh <username>@<host>, confirm it works ...
#     bash harden.sh stage2

set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }
say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

stage1() {
  local user="${1:-}" pubkey="${2:-}"
  [[ -n "$user"   ]] || die "usage: bash harden.sh stage1 <username> \"<ssh-public-key>\""
  [[ -n "$pubkey" ]] || die "public key required — the whole point is to stop using a password"
  [[ "$pubkey" == ssh-* || "$pubkey" == ecdsa-* ]] || die "that does not look like a public key. Do not paste a PRIVATE key here."
  [[ $EUID -eq 0 ]] || die "run as root"

  say "Creating $user"
  if ! id -u "$user" >/dev/null 2>&1; then
    adduser --disabled-password --gecos "" "$user"
  fi
  usermod -aG sudo "$user"

  # adduser --disabled-password locks the password field, so plain `sudo` would
  # prompt for a password this account does not have — and stage2 turns off root
  # login, leaving the Contabo VNC console as the only way back in. Grant
  # passwordless sudo, the same posture the AWS/GCP/Hetzner cloud images ship.
  # Safe here because after stage2 the only way to become this user at all is
  # the private key.
  say "Passwordless sudo for $user"
  printf '%s ALL=(ALL) NOPASSWD:ALL\n' "$user" > "/etc/sudoers.d/90-$user"
  chmod 440 "/etc/sudoers.d/90-$user"
  visudo -cf "/etc/sudoers.d/90-$user" >/dev/null || {
    rm -f "/etc/sudoers.d/90-$user"
    die "sudoers drop-in invalid — removed it rather than leave sudo broken"
  }

  say "Installing authorized key"
  install -d -m 700 -o "$user" -g "$user" "/home/$user/.ssh"
  printf '%s\n' "$pubkey" > "/home/$user/.ssh/authorized_keys"
  chmod 600 "/home/$user/.ssh/authorized_keys"
  chown "$user:$user" "/home/$user/.ssh/authorized_keys"

  say "Firewall"
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ufw fail2ban unattended-upgrades
  # Allow SSH BEFORE enabling, or enabling drops your session.
  ufw allow 22/tcp
  ufw allow 80/tcp
  ufw allow 443/tcp
  ufw default deny incoming
  ufw default allow outgoing
  ufw --force enable
  ufw status verbose

  say "fail2ban"
  # Ubuntu 24.04 ships sshd logging to the journal, so the systemd backend is
  # required — the default file backend silently matches nothing.
  cat > /etc/fail2ban/jail.local <<'JAIL'
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd

[sshd]
enabled = true
JAIL
  systemctl enable --now fail2ban
  systemctl restart fail2ban

  say "Unattended security upgrades"
  cat > /etc/apt/apt.conf.d/20auto-upgrades <<'AUTO'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
AUTO

  say "Timezone -> UTC"
  timedatectl set-timezone UTC

  cat <<NEXT

Stage 1 complete. Password login is STILL ENABLED on purpose.

  Now, WITHOUT closing this session, open a second terminal and run:

      ssh $user@\$(curl -s ifconfig.me)

  Confirm you get in and that 'sudo -v' works. Only then:

      bash harden.sh stage2

NEXT
}

stage2() {
  [[ $EUID -eq 0 ]] || die "run as root"

  say "Disabling password authentication and root login"
  # Written as a drop-in rather than edited in place: survives sshd_config
  # being replaced by a package upgrade, and is trivial to remove if locked out
  # via the Contabo web console.
  cat > /etc/ssh/sshd_config.d/99-hardening.conf <<'SSHD'
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
SSHD

  sshd -t || die "sshd config invalid — NOT restarting. Fix before disconnecting."
  systemctl restart ssh

  cat <<'DONE'

Stage 2 complete. Password and root login are off.

  Verify from a THIRD terminal before closing anything:
      ssh root@<host>          -> must be refused
      ssh <user>@<host>        -> must work

  Locked out? Contabo's web console (VNC) still gets you in. Delete
  /etc/ssh/sshd_config.d/99-hardening.conf and restart ssh.

  Then, in this order:
    - retire the root password stored on your laptop; it authenticates nothing now
    - record the box details in SERVER-RUNBOOK §1
    - CD-08: lsblk, mount the NVMe volume, Postgres data directory goes there

DONE
}

case "${1:-}" in
  stage1) shift; stage1 "$@" ;;
  stage2) shift; stage2 "$@" ;;
  *) die "usage: bash harden.sh {stage1 <user> \"<pubkey>\"|stage2}" ;;
esac
