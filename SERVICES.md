# Services and first sign-in

`./lab urls` prints the addresses. Passwords are in `.env`.

| Service | Address | First sign-in |
|---|---|---|
| Homepage | `homepage.lab.home.arpa` | None needed |
| Nextcloud | `nextcloud.lab.home.arpa` | `admin`, `NEXTCLOUD_PASSWORD` |
| Jellyfin | `jellyfin.lab.home.arpa` | Setup wizard. Media is in `/media` |
| Grafana | `grafana.lab.home.arpa` | `admin`, `GRAFANA_PASSWORD` |
| Uptime Kuma | `kuma.lab.home.arpa` | Create the account on the first visit |
| Portainer | `portainer.lab.home.arpa` | `admin`, `PORTAINER_PASSWORD` |
| AdGuard Home | `adguard.lab.home.arpa` | `admin`, `ADGUARD_PASSWORD` |
| Nginx Proxy Manager | `proxy.lab.home.arpa` | `admin@lab.home.arpa`, `NPM_PASSWORD` |

Prometheus, Alertmanager, the exporters and MariaDB have no address: only other containers can reach them.

## Published ports

| Port | Address | Service |
|---|---|---|
| 53 | `LAB_IP` | AdGuard Home, DNS |
| 80 | `LAB_IP` | Nginx Proxy Manager |
| 8181 | `127.0.0.1` | Nginx Proxy Manager admin, used by `./lab` |

## Adding a service

1. Add it to `compose.yaml` on the `proxy` network, without `ports`.
2. Add a line to `config/proxy-hosts.txt`.
3. Add it to the `services` job in `config/prometheus/prometheus.yml`, and to `config/homepage/services.yaml`.
4. If it keeps data, mount its volume under `/lab/apps/` in the `restic` service. If that data is a database, add the
   service to `FROZEN_DURING_BACKUP` in `lab`.
5. Run `./lab up`.
