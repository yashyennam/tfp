# Pointing the domain at the Contabo box

Runbook for putting the launch page on the VPS. Operational detail —
hardening, tuning, backup, rebuild — lives in `SERVER-RUNBOOK` in Confluence.
This file covers only the DNS cutover and the placeholder deploy.

## Read this first: don't move the apex yet

`thefourthpillar.forum` currently serves from GitHub Pages and works. The VPS
currently serves nothing. Repointing the apex today takes the site dark for
however long the stack takes to come up.

So: **the server goes on `app.thefourthpillar.forum`, and the apex stays on
Pages** until the Next.js app actually exists. That gives you

- zero downtime, and a live launch page that keeps collecting interest
- a separate origin for the dashboard, which you want anyway — auth cookies,
  CSP and session scope should never share an origin with a marketing page
- a real end-to-end test of DNS → Cloudflare → Caddy → container using a page
  that already works, so a failure is unambiguously infrastructure

TECH-BLUEPRINT §0 calls GitHub Pages a placeholder to replace "the moment the
real Next.js app exists." It doesn't exist yet. Move the apex at CD-44, not now.

`CNAME` in the repo root is therefore left alone. It is what binds Pages to the
apex; changing or deleting it is the last step of the cutover, not the first.

## Prerequisites on the box

From `SERVER-RUNBOOK` §2, and from the backlog:

- CD-07 — hardened: non-root sudo user, key-only SSH, ufw on 22/80/443
- CD-08 — NVMe volume mounted
- CD-09 — Docker Engine and Compose installed

> **You are currently logging in as `root`.** `ssh root@169.58.241.100` means
> CD-07 has not been done. Do it before anything else is installed — the box
> has been reachable and scannable since the moment it was provisioned, and
> `PermitRootLogin no` plus key-only auth is the difference between a VPS and
> somebody else's crypto miner.

## Deploy

```bash
# on the box, as the non-root user
git clone https://github.com/yashyennam/tfp.git
cd tfp/deploy
docker compose up -d
docker compose logs -f web        # watch the certificate get issued
```

### If port 80 is already in use

```
failed to bind host port 0.0.0.0:80/tcp: address already in use
```

Contabo's Ubuntu images frequently ship with Apache installed and running, so
the port is taken before Docker ever asks for it. Find the holder:

```bash
ss -tlnp '( sport = :80 or sport = :443 )'
```

Then disable it — `disable --now`, not just `stop`, or it returns on the next
reboot and wins the race against Docker:

```bash
systemctl disable --now apache2      # or nginx, whichever ss reported
docker compose up -d
```

Expect this again on every rebuild (`SERVER-RUNBOOK` §6) — a fresh Contabo
image arrives in the same state, so it belongs in the rebuild checklist rather
than in your memory.

### If the container is up but the certificate never arrives

```
dial tcp: lookup acme-v02.api.letsencrypt.org on 127.0.0.53:53: read udp ... connection refused
```

repeating in `docker compose logs -f web`, cycling through Let's Encrypt then
its ZeroSSL fallback, both failing the same way. `/health` still answers over
plain HTTP — the container is healthy, it just can't resolve any hostname.

`127.0.0.53` is Ubuntu's `systemd-resolved` stub — host-only, unreachable from
inside the container's network namespace. Docker is supposed to detect this and
substitute a real resolver automatically; on this box it didn't. The compose
file now pins `dns: 1.1.1.1, 8.8.8.8` on the `web` service for exactly this
reason — if you're seeing this on an older checkout, `git pull` and:

```bash
docker compose down
docker compose up -d
docker compose logs -f web    # watch for "certificate obtained successfully"
```

Unrelated to the Cloudflare record below — this fails before Caddy gets far
enough to care what `app.thefourthpillar.forum` points at.

## DNS

In Cloudflare, for `app.thefourthpillar.forum`:

| Step | Record | Proxy | Why |
| --- | --- | --- | --- |
| 1 | `A app -> 169.58.241.100` | **DNS only** (grey cloud) | Let Caddy complete the ACME HTTP-01 challenge and get a real certificate. Proxying first is the usual reason this step fails. |
| 2 | verify | — | `curl -I https://app.thefourthpillar.forum/health` returns 200 with a valid cert |
| 3 | same record | **Proxied** (orange cloud) | Turn on the CDN, WAF and DDoS protection — CD-10 |
| 4 | SSL/TLS mode | — | Set **Full (strict)**. Anything less and Cloudflare will accept a bad origin cert, which defeats the point. |

Leave the apex `A`/`ALIAS` records pointing at GitHub Pages throughout.

## Verify

```bash
curl -I  https://app.thefourthpillar.forum/health     # 200, "ok"
curl -sS https://app.thefourthpillar.forum/ | head    # the launch page
curl -I  https://thefourthpillar.forum/               # still GitHub Pages
```

Third one matters as much as the first two — it confirms you did not disturb
the live site.

## When Dokploy arrives (CD-09)

Dokploy runs its own Traefik and wants ports 80 and 443. Run this stack **or**
Dokploy, never both. At that point:

```bash
docker compose -f deploy/docker-compose.yml down
```

then let Dokploy serve the same `index.html`, and later the Next.js app.

## Moving the apex, eventually

Once the dashboard is real and you want the VPS serving the apex too:

1. Add `thefourthpillar.forum` to the Caddyfile alongside the `app.` host
2. Repoint the apex DNS from GitHub Pages to `169.58.241.100`
3. Disable GitHub Pages in repository settings
4. Delete `CNAME` from the repo root — it only exists for Pages

Do these in that order. Deleting `CNAME` first makes Pages drop the custom
domain while DNS still points at it, which is a period of hard 404s.
