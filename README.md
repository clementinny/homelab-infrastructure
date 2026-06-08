# Personal Homelab Infrastructure Project

## Overview

This project represents a personal homelab infrastructure built for learning Linux server administration, Docker containerization, self-hosted services, monitoring, VPN-based remote access, DNS filtering, reverse proxy routing and basic security hardening.

The homelab runs inside an Ubuntu Server virtual machine hosted in VirtualBox on a Windows machine. The main goal of the project is to simulate a small private infrastructure environment similar to what could be found in a junior sysadmin, IT support, NOC or DevOps learning path.

The environment is not exposed directly to the public internet. Remote access is handled through Tailscale, a WireGuard-based mesh VPN.

---

## Project Goals

The main goals of this homelab were:

* Deploy and manage multiple self-hosted services using Docker Compose.
* Learn Linux server administration through SSH.
* Configure a reverse proxy for cleaner service access.
* Implement private remote access using a VPN.
* Set up monitoring, alerting and dashboards.
* Configure DNS-level ad and tracker blocking.
* Apply basic security hardening.
* Create automated backups for important services.
* Build a practical project suitable for a technical CV/portfolio.

---

## Architecture

The current architecture is:

```text
Windows Host
└── VirtualBox
    └── Ubuntu Server VM
        ├── Docker Engine
        ├── Docker Compose services
        ├── Nginx Proxy Manager
        ├── Tailscale VPN
        ├── UFW Firewall
        └── Backup scripts + cron jobs
```

Service access is mainly done through:

```text
User device
→ Tailscale VPN
→ Ubuntu Server VM
→ Nginx Proxy Manager
→ Docker container
```

---

## Technologies Used

* Ubuntu Server
* VirtualBox
* SSH
* Docker Engine
* Docker Compose
* Nginx Proxy Manager
* Tailscale VPN
* AdGuard Home
* Nextcloud
* Jellyfin
* Uptime Kuma
* Grafana
* Prometheus
* Node Exporter
* cAdvisor
* Portainer
* Homepage
* Bash scripting
* Cron jobs
* UFW firewall
* WinSCP / SFTP

---

## Services Deployed

### Nextcloud

Nextcloud was deployed as a private cloud storage service using Docker Compose and MariaDB.

Main features configured:

* Private cloud storage
* MariaDB database backend
* Persistent Docker volumes
* Access through Nginx Proxy Manager
* Two-Factor Authentication enabled
* Automated database and configuration backups
* Background jobs configured through cron

Access:

```text
http://nextcloud.local
```

---

### Jellyfin

Jellyfin was deployed as a self-hosted media server.

Main features configured:

* Media library hosting
* Persistent configuration and cache folders
* Media folder mounted into the container
* Access through Nginx Proxy Manager
* Direct host port exposure removed during hardening

Access:

```text
http://jellyfin.local
```

---

### Uptime Kuma

Uptime Kuma was deployed for uptime monitoring.

Main features configured:

* Service availability monitoring
* Discord webhook notifications
* Monitoring for web services and ports
* Persistent storage
* Access through Nginx Proxy Manager

Access:

```text
http://kuma.local
```

---

### Grafana + Prometheus + Node Exporter + cAdvisor

A monitoring stack was deployed to observe system and container metrics.

Components:

* Prometheus for metrics collection
* Node Exporter for host metrics
* cAdvisor for Docker container metrics
* Grafana for dashboards and visualization

Grafana was connected to Prometheus as a data source. A Node Exporter dashboard was imported for visual monitoring.

Access:

```text
http://grafana.local
```

During security hardening, direct access to Prometheus, cAdvisor and Node Exporter was reduced so that metrics are mainly consumed internally.

---

### Nginx Proxy Manager

Nginx Proxy Manager was deployed as a reverse proxy.

Main features configured:

* Proxy hosts for self-hosted services
* Local service domains
* Centralized routing to containers
* Docker internal network integration

Examples of local domains:

```text
homepage.local
nextcloud.local
jellyfin.local
kuma.local
grafana.local
portainer.local
```

Access:

```text
http://100.65.149.41:8181
```

---

### Homepage

Homepage was deployed as a central dashboard for accessing homelab services.

Services included in the dashboard:

* Nextcloud
* Jellyfin
* Uptime Kuma
* Grafana
* Prometheus
* Portainer
* Nginx Proxy Manager
* AdGuard Home
* Tailscale

Access:

```text
http://homepage.local
```

---

### Portainer

Portainer was deployed as a Docker management interface.

Main features configured:

* Container overview
* Docker volume/network visibility
* Web-based Docker administration

During hardening, the direct HTTP port was removed and only the HTTPS port remained exposed.

Access:

```text
http://portainer.local
```

---

### AdGuard Home

AdGuard Home was deployed as a DNS filtering and ad-blocking service.

Main features configured:

* DNS-level ad and tracker blocking
* DNS query logging
* Manual DNS testing from Windows
* Integration into Homepage
* Monitoring through Uptime Kuma

Test result:

```text
doubleclick.net → 0.0.0.0
```

This confirmed that AdGuard Home was correctly blocking advertising/tracking domains.

Access:

```text
http://100.65.149.41:3003
```

---

## Networking

The Ubuntu Server VM runs behind VirtualBox NAT. SSH access from Windows is done using VirtualBox port forwarding:

```text
Host: 127.0.0.1:2222
Guest: Ubuntu VM port 22
```

SSH command:

```bash
ssh miron@127.0.0.1 -p 2222
```

Remote private access is handled through Tailscale.

Tailscale IP used by the homelab:

```text
100.65.149.41
```

---

## Reverse Proxy Setup

Most services are connected to a shared Docker network named:

```text
proxy
```

Nginx Proxy Manager uses this Docker network to route requests directly to container names.

Example:

```text
grafana.local
→ Nginx Proxy Manager
→ grafana:3000
```

This avoids exposing every service directly through host ports.

---

## Security Hardening

Several basic hardening steps were applied:

* UFW firewall enabled.
* Default incoming connections denied.
* Outgoing connections allowed.
* SSH allowed.
* Tailscale interface allowed.
* Nextcloud Two-Factor Authentication enabled.
* Unnecessary Docker host port mappings removed.
* Portainer HTTP port removed.
* AdGuard setup port removed after installation.
* Services routed through Nginx Proxy Manager instead of direct host ports.
* No public router port forwarding configured.
* Access mainly restricted through Tailscale VPN.

UFW rules:

```text
allow 22/tcp
allow in on tailscale0
default deny incoming
default allow outgoing
```

---

## Backup Strategy

Automated backup scripts were created using Bash and cron.

### General Homelab Backup

A script was created to back up selected homelab service configurations.

### Nextcloud Backup

A separate script was created for Nextcloud.

It backs up:

* Nextcloud MariaDB database
* Nextcloud configuration folder

Backup files are stored in:

```text
/home/miron/homelab/backups/nextcloud
```

Cron is used to run the backup automatically every day.

Nextcloud background jobs were also configured using cron to improve maintenance and reliability.

---

## Current Limitations

This homelab is designed as a private learning environment, not as a production-grade public server.

Current limitations:

* Services are not exposed publicly on the internet.
* HTTPS with public certificates is not configured yet.
* External backup storage is understood but not currently used.
* TrueNAS/ZFS storage is planned as a future separate lab.
* Proxmox virtualization is planned as a future separate lab.
* Some services are intended for educational use only.

---

## Future Improvements

Planned future improvements:

* TrueNAS SCALE / ZFS storage lab
* Proxmox VE lab
* Manual WireGuard VPN configuration
* Gitea self-hosted Git service
* More advanced backup strategy
* HTTPS with a real domain and DNS challenge
* Better documentation with screenshots and diagrams
* Infrastructure diagram
* Service table with ports and access methods

---

## Skills Practiced

This project helped develop practical skills in:

* Linux server administration
* Docker and Docker Compose
* Container networking
* Reverse proxy configuration
* VPN-based private access
* DNS filtering
* Monitoring and alerting
* Dashboarding with Grafana
* Backup automation
* Basic firewall configuration
* Self-hosted cloud services
* Service hardening
* Troubleshooting network and container issues

---

## CV Summary

Personal Homelab Infrastructure Project — Built and administered an Ubuntu Server homelab using Docker Compose, Nginx Proxy Manager, Tailscale VPN, Nextcloud, Jellyfin, AdGuard Home, Uptime Kuma, Grafana, Prometheus and Portainer. Implemented monitoring, Discord alerts, DNS filtering, reverse proxy routing, automated backups, UFW firewall rules, Nextcloud 2FA and reduced exposed Docker ports.
