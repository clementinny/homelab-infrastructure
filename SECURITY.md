# Homelab Security Notes

This file documents the basic security hardening steps applied to the personal homelab infrastructure project.

## Security Model

The homelab is designed as a private learning environment, not as a public production server.

The main security approach is:

```text
No public router port forwarding
Private access through Tailscale VPN
Reverse proxy routing through Nginx Proxy Manager
Reduced direct Docker port exposure
Basic firewall rules
Strong service passwords
Nextcloud Two-Factor Authentication
Automated backups
```

---

## Remote Access

Remote access is handled using Tailscale, a WireGuard-based mesh VPN.

The homelab server is reachable through its Tailscale IP:

```text
100.65.149.41
```

This allows private access to services without exposing them directly to the public internet.

---

## Firewall

UFW was enabled on the Ubuntu Server VM.

Rules applied:

```text
default deny incoming
default allow outgoing
allow 22/tcp
allow in on tailscale0
```

This means:

* Incoming connections are blocked by default.
* Outgoing traffic is allowed.
* SSH is allowed for server administration.
* Traffic coming through the Tailscale interface is allowed.

UFW status can be checked with:

```bash
sudo ufw status numbered
```

---

## Docker Port Hardening

Several Docker services initially exposed direct host ports.

During hardening, unnecessary ports were removed from Docker Compose files.

Examples:

* AdGuard Home setup port was removed after installation.
* Portainer HTTP port `9000` was removed.
* Homepage, Uptime Kuma, Grafana and Jellyfin were moved behind Nginx Proxy Manager.
* Direct access to monitoring exporters was reduced where possible.

The goal is to use this pattern:

```text
User
→ Tailscale
→ Nginx Proxy Manager
→ Docker container
```

instead of exposing every service directly as:

```text
User
→ Server IP:container_port
```

---

## Nextcloud Security

Nextcloud security improvements:

* Two-Factor Authentication enabled.
* MariaDB database backend used.
* Automated database backup configured.
* Automated configuration backup configured.
* Background jobs configured through cron.

Nextcloud is accessed through:

```text
http://nextcloud.local
```

The service is intended for private use through Tailscale, not public internet exposure.

---

## DNS Filtering

AdGuard Home was deployed as a DNS filtering service.

It blocks known advertising and tracking domains at DNS level.

Example blocked domain:

```text
doubleclick.net → 0.0.0.0
```

AdGuard Home is currently used as a tested DNS filtering service. It is not permanently forced as the default DNS for all devices on the university network.

---

## Monitoring and Alerts

Uptime Kuma was configured to monitor service availability.

Discord webhook alerts were configured to notify when monitored services go down or recover.

Grafana and Prometheus are used for system and container metrics.

---

## Backup Security

Automated backups were configured using Bash scripts and cron jobs.

Nextcloud backup includes:

* MariaDB database dump
* Nextcloud configuration archive

Backup location:

```text
/home/miron/homelab/backups/nextcloud
```

External backup storage is recommended for future improvement, because backups stored only inside the VM do not protect against VM disk failure.

---

## Current Security Limitations

Current limitations:

* HTTPS with trusted public certificates is not configured yet.
* External backups are not currently used.
* The setup is not intended for public internet exposure.
* Some admin panels are still accessible inside the private Tailscale network.
* Docker group access should be treated carefully because Docker administration can effectively grant root-level control.

---

## Future Security Improvements

Planned improvements:

* External backup copy to another disk or NAS
* HTTPS using a real domain and DNS challenge
* More restrictive Tailscale ACLs
* More complete service authentication
* Regular update procedure for containers and Ubuntu packages
* Optional fail2ban for SSH if public exposure is ever added
* Separate storage lab using TrueNAS/ZFS
