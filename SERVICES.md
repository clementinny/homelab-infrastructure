# Homelab Services

This file documents the main services deployed in the personal homelab infrastructure project.

## Service Overview

| Service             | Purpose                         | Access Method               | Notes                                            |
| ------------------- | ------------------------------- | --------------------------- | ------------------------------------------------ |
| Nginx Proxy Manager | Reverse proxy and local routing | `http://100.65.149.41:8181` | Used to route local domains to Docker containers |
| Homepage            | Central dashboard               | `http://homepage.local`     | Main service portal                              |
| Nextcloud           | Private cloud storage           | `http://nextcloud.local`    | Uses MariaDB, 2FA and automated backups          |
| Jellyfin            | Media server                    | `http://jellyfin.local`     | Used for self-hosted media streaming             |
| Uptime Kuma         | Uptime monitoring               | `http://kuma.local`         | Sends alerts through Discord webhook             |
| Grafana             | Metrics dashboard               | `http://grafana.local`      | Connected to Prometheus                          |
| Prometheus          | Metrics database                | Internal Docker network     | Collects metrics from exporters                  |
| Node Exporter       | Host metrics exporter           | Internal Docker network     | Provides Linux host metrics                      |
| cAdvisor            | Container metrics exporter      | Internal Docker network     | Provides Docker container metrics                |
| Portainer           | Docker management UI            | `http://portainer.local`    | Used for Docker container management             |
| AdGuard Home        | DNS filtering / ad blocker      | `http://100.65.149.41:3003` | Blocks ads and trackers at DNS level             |
| Tailscale           | Private VPN access              | Tailscale network           | WireGuard-based mesh VPN                         |

---

## Local Domains

The following local domains are routed through Nginx Proxy Manager:

```text
homepage.local
nextcloud.local
jellyfin.local
kuma.local
grafana.local
portainer.local
```

These domains are mapped on the Windows host using the local `hosts` file.

Example:

```text
100.65.149.41 homepage.local
100.65.149.41 nextcloud.local
100.65.149.41 jellyfin.local
100.65.149.41 kuma.local
100.65.149.41 grafana.local
100.65.149.41 portainer.local
```

---

## Docker Networking

Most services are connected to a shared Docker network named:

```text
proxy
```

This allows Nginx Proxy Manager to forward traffic directly to container names instead of using exposed host ports.

Example:

```text
grafana.local
→ Nginx Proxy Manager
→ grafana:3000
```

---

## Exposed Host Ports

After hardening, unnecessary direct host port mappings were reduced.

Important exposed ports:

| Port | Service                   | Reason                                       |
| ---- | ------------------------- | -------------------------------------------- |
| 22   | SSH                       | Server administration                        |
| 53   | AdGuard Home              | DNS filtering                                |
| 80   | Nginx Proxy Manager       | HTTP reverse proxy                           |
| 443  | Nginx Proxy Manager       | HTTPS reverse proxy, reserved for future use |
| 8181 | Nginx Proxy Manager Admin | Reverse proxy administration                 |
| 9443 | Portainer                 | Docker management over HTTPS                 |
| 3003 | AdGuard Home              | DNS filtering dashboard                      |

Some internal container ports may still appear in Docker, but they are not necessarily exposed on the host unless mapped as `0.0.0.0:PORT->PORT`.

---

## Monitoring Stack

The monitoring stack includes:

```text
Grafana
Prometheus
Node Exporter
cAdvisor
```

The intended monitoring flow is:

```text
Grafana
→ Prometheus
→ Node Exporter / cAdvisor
```

Grafana is the main user-facing dashboard. Prometheus, Node Exporter and cAdvisor are mainly intended to communicate internally.

---

## DNS Filtering

AdGuard Home was configured as a self-hosted DNS filtering service.

Manual test from Windows:

```powershell
nslookup doubleclick.net 100.65.149.41
```

Expected blocked result:

```text
0.0.0.0
::
```

This confirms that advertising/tracking domains are being blocked at DNS level.
