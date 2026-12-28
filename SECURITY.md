# Security

The lab is private: there is no port forwarding on the router, and the services are meant to be reached only through Tailscale.

## What protects it

| Measure | Where |
|---|---|
| Published ports are bound to one address (`LAB_IP`), never to `0.0.0.0` | `compose.yaml`, tested by `./lab check` |
| The proxy's admin port is bound to `127.0.0.1` | `compose.yaml` |
| The database and metrics networks have no internet access | `internal: true` in `compose.yaml` |
| Passwords are random, per install, and never committed | `./lab init`, `.env` |
| Containers cannot gain new privileges | `no-new-privileges` in `compose.yaml` |
| Backups are encrypted before they leave the machine | restic |
| Image versions are pinned | `compose.yaml` |

## UFW and Docker

UFW alone is not enough. Docker adds its own rules ahead of UFW's, so a port published on `0.0.0.0` is reachable even
with `default deny incoming`. UFW still matters for everything that is not a container, such as SSH:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow in on tailscale0
sudo ufw enable
```

## Known limits

- Portainer has the Docker socket, which is equivalent to root on the machine. Its password matters most.
- cAdvisor and node-exporter can read the host's file system. They are only on the metrics network.
- Every device in the tailnet can open the sign-in pages. Tailscale ACLs can narrow that.
- Traffic behind the VPN is plain HTTP.
- `.env` holds every password. Only its owner can read it, but it is not encrypted.

## After the first start

- Finish the setup of Jellyfin and Uptime Kuma straight away: until then, anyone in the tailnet can.
- Turn on two-factor sign-in in Nextcloud under **Personal settings → Security**.
- Store a copy of `RESTIC_PASSWORD` outside the machine. Without it the backups cannot be opened.
