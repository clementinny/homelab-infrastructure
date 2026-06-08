# Homelab Architecture

This document describes the architecture of the personal homelab infrastructure project.

## High-Level Architecture

The homelab runs inside an Ubuntu Server virtual machine hosted on a Windows machine using VirtualBox.

```text
Windows Host
└── VirtualBox
    └── Ubuntu Server VM
        ├── Docker Engine
        ├── Docker Compose
        ├── Nginx Proxy Manager
        ├── Tailscale VPN
        ├── UFW Firewall
        ├── Monitoring Stack
        ├── Self-hosted Applications
        └── Backup Scripts
```

The purpose of this architecture is to simulate a small private infrastructure environment for learning Linux administration, Docker, networking, monitoring, backups and basic security hardening.

---

## Access Flow

Most services are accessed through the following flow:

```text
User Device
→ Tailscale VPN
→ Ubuntu Server VM
→ Nginx Proxy Manager
→ Docker Container
```

Example:

```text
Browser
→ http://grafana.local
→ Nginx Proxy Manager
→ grafana:3000
```

This allows services to be accessed using readable local names instead of direct IP and port combinations.

---

## Network Design

The Ubuntu Server VM is running behind VirtualBox NAT.

SSH access from Windows is provided using VirtualBox port forwarding:

```text
Windows 127.0.0.1:2222
→ VirtualBox NAT
→ Ubuntu VM port 22
```

SSH command:

```bash
ssh miron@127.0.0.1 -p 2222
```

Remote private access is handled using Tailscale.

Homelab Tailscale IP:

```text
100.65.149.41
```

This allows services to be reached privately without exposing them to the public internet.

---

## Docker Network Architecture

A shared Docker network named `proxy` is used for services that need to be routed through Nginx Proxy Manager.

```text
Docker network: proxy
├── nginx-proxy-manager
├── homepage
├── nextcloud
├── jellyfin
├── uptime-kuma
├── grafana
├── portainer
└── adguardhome
```

Nginx Proxy Manager can forward traffic directly to containers using their container names.

Example:

```text
jellyfin.local
→ nginx-proxy-manager
→ jellyfin:8096
```

This reduces the need to expose every service directly on the host.

---

## Service Routing

Local domains are mapped on the Windows host using the `hosts` file.

Example entries:

```text
100.65.149.41 homepage.local
100.65.149.41 nextcloud.local
100.65.149.41 jellyfin.local
100.65.149.41 kuma.local
100.65.149.41 grafana.local
100.65.149.41 portainer.local
```

Nginx Proxy Manager then routes each local domain to the correct Docker container.

| Local Domain      | Target Container | Internal Port |
| ----------------- | ---------------- | ------------- |
| `homepage.local`  | `homepage`       | `3000`        |
| `nextcloud.local` | `nextcloud`      | `80`          |
| `jellyfin.local`  | `jellyfin`       | `8096`        |
| `kuma.local`      | `uptime-kuma`    | `3001`        |
| `grafana.local`   | `grafana`        | `3000`        |
| `portainer.local` | `portainer`      | `9443`        |

---

## Monitoring Architecture

The monitoring stack is built using Grafana, Prometheus, Node Exporter and cAdvisor.

```text
Grafana
→ Prometheus
→ Node Exporter
→ cAdvisor
```

Responsibilities:

* Grafana displays dashboards and visualizations.
* Prometheus stores and queries metrics.
* Node Exporter provides Linux host metrics.
* cAdvisor provides Docker container metrics.

The intended design is to expose Grafana as the main user-facing dashboard, while Prometheus and exporters communicate internally.

---

## Uptime Monitoring and Alerts

Uptime Kuma is used to monitor service availability.

```text
Uptime Kuma
→ Monitored Services
→ Discord Webhook Alerts
```

Monitored services can include:

* Nextcloud
* Jellyfin
* Grafana
* Portainer
* AdGuard Home
* Nginx Proxy Manager
* DNS port checks

Discord alerts notify when a service goes down or recovers.

---

## DNS Filtering Architecture

AdGuard Home was added as a DNS filtering service.

```text
Client DNS query
→ AdGuard Home
→ Upstream DNS provider
```

AdGuard Home can block advertising and tracking domains at DNS level.

Example test:

```powershell
nslookup doubleclick.net 100.65.149.41
```

Expected blocked result:

```text
0.0.0.0
::
```

The service is currently available for controlled testing and can be used by clients that manually set the homelab IP as DNS server.

---

## Security Architecture

The security model is based on private access and reduced exposure.

Main security components:

```text
Tailscale VPN
UFW firewall
Nginx Proxy Manager
Reduced Docker port exposure
Nextcloud 2FA
Strong service passwords
Automated backups
```

UFW rules:

```text
default deny incoming
default allow outgoing
allow 22/tcp
allow in on tailscale0
```

The system is not exposed directly to the public internet and does not use router port forwarding.

---

## Backup Architecture

Backup scripts are stored in:

```text
/home/miron/scripts
```

Backup data is stored in:

```text
/home/miron/homelab/backups
```

Nextcloud backups include:

```text
MariaDB database dump
Nextcloud configuration archive
```

Cron jobs are used to automate backup execution.

Example backup flow:

```text
Cron
→ Bash backup script
→ MariaDB dump
→ Config archive
→ Local backup folder
```

External backup storage is planned as a future improvement.

---

## Current Architecture Summary

```text
Windows Host
└── VirtualBox
    └── Ubuntu Server VM
        ├── Tailscale VPN
        ├── UFW Firewall
        ├── Docker Engine
        │   ├── Nginx Proxy Manager
        │   ├── Homepage
        │   ├── Nextcloud + MariaDB
        │   ├── Jellyfin
        │   ├── Uptime Kuma
        │   ├── Grafana
        │   ├── Prometheus
        │   ├── Node Exporter
        │   ├── cAdvisor
        │   ├── Portainer
        │   └── AdGuard Home
        └── Bash + Cron Backups
```

---

## Future Architecture Improvements

Planned future improvements:

* TrueNAS SCALE / ZFS storage lab
* Proxmox VE lab
* Manual WireGuard VPN setup
* External backup location
* HTTPS with real domain and DNS challenge
* More restrictive access policies
* Gitea for self-hosted Git repositories
