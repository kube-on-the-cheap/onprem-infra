# NAS and Home Assistant certificates

`*.homelab.blacksd.dev` for services outside the cluster. The cluster keeps its own wildcard from cert-manager; these are independent certificates for the same names (Let's Encrypt allows that; the duplicate limit is 5 per week per identical name set).

All issuers validate with DNS-01 against the public `homelab.blacksd.dev` zone at DigitalOcean. Technitium (192.168.20.200) only serves the internal half of the split DNS: add internal A records there, never ACME records.

| Host | Issuer | Certificate lands in | Consumers |
|---|---|---|---|
| NAS (192.168.20.15) | certbot container (Arc Container, `compose.yaml`) | `/volume3/containers/certbot/etc/live/homelab.blacksd.dev/` | DSM, via `dsm-deploy-cert.sh` (reverse proxy entries such as `media`, and DSM itself) |
| HA OS (192.168.20.200) | Let's Encrypt add-on (certbot) | `/ssl/fullchain.pem`, `/ssl/privkey.pem` | Home Assistant or a proxy add-on, by path |

## NAS

### One-time setup

1. DigitalOcean: create a token for the NAS only, custom scopes `domain:read`, `domain:create`, `domain:update`, `domain:delete`.
2. On the NAS, as root:

   ```sh
   sudo mkdir -p /volume3/containers/certbot/{etc,lib,secrets}
   sudo chmod 0700 /volume3/containers/certbot/secrets
   sudo install -m 0600 /dev/null /volume3/containers/certbot/secrets/digitalocean.ini
   sudo vi /volume3/containers/certbot/secrets/digitalocean.ini   # see digitalocean.ini.example
   sudo install -m 0750 dsm-deploy-cert.sh /volume3/containers/certbot/dsm-deploy-cert.sh
   ```

3. Arc Container: create project `certbot` in `/volume3/containers/certbot` from `compose.yaml` (Arc does not always use the folder you expect; check with `docker inspect certbot`). On first start it issues the certificate (about 2-3 minutes, mostly DNS propagation wait). Check the log for `Successfully received certificate`.
4. Run the deploy once by hand: `sudo /volume3/containers/certbot/dsm-deploy-cert.sh`. It creates the DSM certificate `homelab.blacksd.dev wildcard (certbot)`.
5. Control Panel > Security > Certificate > Settings: assign it to DSM and to every reverse proxy entry (`media.homelab.blacksd.dev`, later `music...`).
6. Run the deploy script again: it must print `DSM already has serial ...; nothing to do`. If it imports again instead, DSM's `_archive/INFO` index has a different format than expected; the script still works, but it will log in and re-import on every run.
7. Control Panel > Task Scheduler > Create > Scheduled Task > User-defined script:
   - User: `root`, schedule daily.
   - Command: `/volume3/containers/certbot/dsm-deploy-cert.sh`
   - Settings: "Send run details by email" + "Send run details only when the script terminates abnormally" (needs Control Panel > Notification > Email).

### What alerts you

- certbot cannot renew: the deploy script fails once the certificate is within 21 days of expiry, every day until fixed.
- DSM import fails (login, API change): the deploy script fails.
- Both report through the Task Scheduler email.

## Home Assistant OS

1. Install the official **Let's Encrypt** add-on. Configuration:

   ```yaml
   email: marco.bulgarini+letsencrypt-ha@gmail.com
   domains:
     - "*.homelab.blacksd.dev"
     - homelab.blacksd.dev
   certfile: fullchain.pem
   keyfile: privkey.pem
   challenge: dns
   dns:
     provider: dns-digitalocean
     digitalocean_token: <dedicated HA token>
     propagation_seconds: 120
   ```

2. The add-on runs once and exits; it renews when started. Add an automation that starts it weekly (`hassio.addon_start`, slug `core_letsencrypt`) and restarts whatever reads the files afterwards.
3. Point the consumer at `/ssl/fullchain.pem` and `/ssl/privkey.pem`, e.g. the NGINX SSL proxy add-on for `homeassistant.homelab.blacksd.dev`, with `http: use_x_forwarded_for: true` and `trusted_proxies: [172.30.33.0/24]` in `configuration.yaml`.
