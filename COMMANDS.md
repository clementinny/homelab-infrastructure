# Useful Homelab Commands

This file contains useful commands used during the personal homelab infrastructure project.

---

## SSH Access

Connect from Windows PowerShell to the Ubuntu Server VM:

```bash
ssh miron@127.0.0.1 -p 2222
```

The SSH connection uses VirtualBox NAT port forwarding:

```text
Windows host port 2222
→ Ubuntu VM port 22
```

---

## System Information

Check disk usage:

```bash
df -h
```

Check block devices and partitions:

```bash
lsblk
```

Check memory usage:

```bash
free -h
```

Check running processes:

```bash
top
```

or:

```bash
htop
```

---

## Docker Commands

List running containers:

```bash
docker ps
```

List containers with names and ports:

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}"
```

Check Docker disk usage:

```bash
docker system df
```

Start services from a Docker Compose folder:

```bash
docker compose up -d
```

Stop services from a Docker Compose folder:

```bash
docker compose down
```

Restart services:

```bash
docker compose restart
```

View logs for a container:

```bash
docker logs container_name --tail=50
```

Example:

```bash
docker logs homepage --tail=50
```

---

## Docker Network

Create the shared proxy network:

```bash
docker network create proxy
```

Inspect the proxy network:

```bash
docker network inspect proxy
```

Test container-to-container routing from Nginx Proxy Manager:

```bash
docker exec -it nginx-proxy-manager curl -I http://jellyfin:8096
docker exec -it nginx-proxy-manager curl -I http://uptime-kuma:3001
docker exec -it nginx-proxy-manager curl -I http://homepage:3000
docker exec -it nginx-proxy-manager curl -I http://grafana:3000
```

For Portainer using HTTPS:

```bash
docker exec -it nginx-proxy-manager curl -k -I https://portainer:9443
```

---

## Tailscale

Show Tailscale IP:

```bash
tailscale ip -4
```

Show Tailscale status:

```bash
tailscale status
```

Bring Tailscale up:

```bash
sudo tailscale up
```

---

## Firewall / UFW

Check firewall status:

```bash
sudo ufw status verbose
```

Check numbered firewall rules:

```bash
sudo ufw status numbered
```

Set default firewall rules:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
```

Allow SSH:

```bash
sudo ufw allow 22/tcp
```

Allow traffic coming from Tailscale:

```bash
sudo ufw allow in on tailscale0
```

Enable UFW:

```bash
sudo ufw enable
```

---

## Port Checking

Check listening ports:

```bash
sudo ss -lntup
```

Check if a specific port is listening:

```bash
sudo ss -lntup | grep ':80'
```

---

## AdGuard Home DNS Testing

Test DNS resolution through AdGuard Home:

```powershell
nslookup google.com 100.65.149.41
```

Test blocked domain:

```powershell
nslookup doubleclick.net 100.65.149.41
```

Expected blocked result:

```text
0.0.0.0
::
```

Flush Windows DNS cache:

```powershell
ipconfig /flushdns
```

---

## Nextcloud Commands

Run Nextcloud cron manually:

```bash
docker exec -u www-data nextcloud php -f /var/www/html/cron.php
```

Add trusted domain:

```bash
docker exec -u www-data -it nextcloud php occ config:system:set trusted_domains 2 --value=100.65.149.41
```

Show trusted domains:

```bash
docker exec -u www-data -it nextcloud php occ config:system:get trusted_domains
```

---

## Backup Commands

Run general homelab backup manually:

```bash
/home/miron/scripts/backup-homelab.sh
```

Run Nextcloud backup manually:

```bash
/home/miron/scripts/backup-nextcloud.sh
```

Check Nextcloud backup files:

```bash
ls -lh /home/miron/homelab/backups/nextcloud
```

Check cron jobs:

```bash
crontab -l
```

Edit cron jobs:

```bash
crontab -e
```

Example Nextcloud backup cron job:

```text
30 3 * * * /home/miron/scripts/backup-nextcloud.sh >> /home/miron/homelab/backups/nextcloud/backup.log 2>&1
```

Example Nextcloud background job cron:

```text
*/5 * * * * docker exec -u www-data nextcloud php -f /var/www/html/cron.php
```

---

## LVM Disk Extension

Check volume groups:

```bash
sudo vgs
```

Extend the Ubuntu logical volume using all free space:

```bash
sudo lvextend -r -l +100%FREE /dev/mapper/ubuntu--vg-ubuntu--lv
```

Check result:

```bash
df -h
```

---

## Service Folders

Main homelab folder:

```bash
/home/miron/homelab
```

Documentation folder:

```bash
/home/miron/homelab-documentation
```

Scripts folder:

```bash
/home/miron/scripts
```

Backups folder:

```bash
/home/miron/homelab/backups
```

---

## Common Service Paths

```text
/home/miron/homelab/nextcloud
/home/miron/homelab/jellyfin
/home/miron/homelab/uptime-kuma
/home/miron/homelab/homepage
/home/miron/homelab/monitoring
/home/miron/homelab/portainer
/home/miron/homelab/adguardhome
/home/miron/homelab/nginx-proxy-manager
```

---

## Useful Troubleshooting

Restart a specific stack:

```bash
cd /home/miron/homelab/service-folder
docker compose restart
```

Recreate a stack after editing `compose.yml`:

```bash
docker compose up -d
```

Check logs:

```bash
docker logs container_name --tail=100
```

Check whether containers are healthy/running:

```bash
docker ps
```

Check free disk space:

```bash
df -h
```

Check Docker storage usage:

```bash
docker system df
```
