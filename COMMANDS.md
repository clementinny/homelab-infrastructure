# Setup and commands

## Prepare the machine

Any Ubuntu Server works, including a VirtualBox VM. Install [Docker Engine with the Compose plugin](https://docs.docker.com/engine/install/ubuntu/)
and [Tailscale](https://tailscale.com/download/linux), then:

```bash
sudo apt install curl jq openssl
sudo usermod -aG docker "$USER"   # sign out and in again; this gives root-level control
sudo tailscale up
```

Docker can start before Tailscale has its address, and then ports 53 and 80 cannot be opened. This setting lets
them open anyway:

```bash
echo 'net.ipv4.ip_nonlocal_bind=1' | sudo tee /etc/sysctl.d/90-homelab.conf
sudo sysctl --system
```

Set the firewall rules from [SECURITY.md](SECURITY.md), then run `./lab up`.

## Use it from other devices

In the Tailscale admin console, under **DNS**, add a nameserver with the lab's Tailscale IP. Restrict it to
`lab.home.arpa` for the names only, or make it global to block ads everywhere.

## Useful checks

| Question | Command |
|---|---|
| Does everything work? | `./lab check` |
| What is running? | `docker compose ps` |
| Why does a service fail? | `docker compose logs --tail 100 nextcloud` |
| Is an ad server blocked? | `nslookup doubleclick.net <LAB_IP>` should answer `0.0.0.0` |
| Which ports are open? | `sudo ss -lntup` |
| How full is the disk? | `df -h` and `docker system df` |
| Which backups exist? | `./lab backups` |

## Moving to a new machine

1. Prepare the machine as above and clone the repository.
2. Copy `.env` from the old machine, set the new `LAB_IP`, and make the old backups available at `BACKUP_DIR` or
   `RESTIC_REPOSITORY`.
3. Run `./lab restore`.
4. In AdGuard Home, under **Filters → DNS rewrites**, change the address of `*.lab.home.arpa` to the new `LAB_IP`.

## VirtualBox notes

SSH through NAT, with port 2222 on Windows forwarded to port 22 in the VM:

```bash
ssh <user>@127.0.0.1 -p 2222
```

Ubuntu's installer often leaves half of the disk unused. To take the rest:

```bash
sudo lvextend -r -l +100%FREE /dev/mapper/ubuntu--vg-ubuntu--lv
```
