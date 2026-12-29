# Architecture

Everything is one Compose project, [`compose.yaml`](compose.yaml), on one Ubuntu Server machine. The first lab ran in a
VirtualBox VM on Windows; nothing here depends on that.

## How a request travels

1. The device asks AdGuard Home for `grafana.lab.home.arpa`. One rewrite rule sends `*.lab.home.arpa` to the lab, so no
   device needs an edited `hosts` file.
2. The request goes through Tailscale to Nginx Proxy Manager, the only web server with a published port.
3. The proxy looks up the name and passes the request to `grafana:3000` on the Docker network.

The names and targets are listed in [`config/proxy-hosts.txt`](config/proxy-hosts.txt). `./lab up` creates the missing
ones through the proxy's API and `./lab check` tests the same list.

`home.arpa` is the domain reserved for home networks (RFC 8375). The first version used `.local`, which belongs to
multicast DNS and resolves unreliably on some devices.

## Networks

| Network | Who is on it | Internet |
|---|---|---|
| `proxy` | The proxy and everything it serves, blackbox, Alertmanager | yes |
| `metrics` | Prometheus, exporters, Grafana, Homepage, Alertmanager | no |
| `database` | MariaDB, Nextcloud | no |

## Monitoring

- **blackbox-exporter** asks each service whether it answers, and asks AdGuard whether an ad server is still blocked.
- **node-exporter** and **cAdvisor** measure the machine and the containers.
- **Prometheus** stores 30 days and evaluates [`alerts.yml`](config/prometheus/alerts.yml).
- **Alertmanager** groups alerts and sends them to Discord, once when a problem starts and once when it ends.
- **Grafana** gets its data source and dashboard from files, so a new install looks the same.
- **Uptime Kuma** is there for its uptime history page. Its monitors are added by hand.

The alert rules have [their own tests](tests/alerts.test.yml): a restart of under a minute must stay quiet, and a real
outage must not.

## Backups

`./lab backup` makes two encrypted restic snapshots with a shared `run-...` tag:

| Snapshot | Contents | How it is kept consistent |
|---|---|---|
| `nextcloud` | Files, settings and a MariaDB dump | Maintenance mode |
| `apps` | Proxy, AdGuard settings, Uptime Kuma, Jellyfin, Portainer, Grafana | The services that keep a database file are paused |

It keeps 7 daily, 4 weekly and 6 monthly snapshots, checks the repository, and writes the time of success to a file that
Prometheus reads. Metrics history, media files and the Jellyfin cache are left out.
