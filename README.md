# Homelab

[![test](https://github.com/clementinny/homelab-infrastructure/actions/workflows/test.yml/badge.svg)](https://github.com/clementinny/homelab-infrastructure/actions/workflows/test.yml)

A private cloud, media server, ad-blocking DNS and full monitoring on one Ubuntu machine.
It starts with one command, is reachable only through a VPN, and can be rebuilt from its own backups.

```bash
git clone https://github.com/clementinny/homelab-infrastructure homelab && cd homelab
./lab up
```

That creates random passwords, starts 15 containers, gives every service a name such as
`nextcloud.lab.home.arpa`, and then checks that each one answers.

![Homepage with every service and a green dot next to each](docs/images/homepage.png)

## What runs here

```mermaid
flowchart LR
    device([Phone or laptop]) -->|Tailscale VPN| dns & proxy

    subgraph host[Ubuntu Server]
        dns[AdGuard Home<br/>names + ad blocking]
        proxy[Nginx Proxy Manager]

        subgraph apps[Apps]
            homepage[Homepage]
            nextcloud[Nextcloud]
            jellyfin[Jellyfin]
            portainer[Portainer]
            kuma[Uptime Kuma]
        end

        subgraph metrics[Metrics network, no internet]
            grafana[Grafana]
            prometheus[Prometheus]
            exporters[node-exporter<br/>cAdvisor<br/>blackbox]
        end

        subgraph database[Database network, no internet]
            db[(MariaDB)]
        end

        alerts[Alertmanager]
        restic[restic backup]
    end

    proxy --> apps & grafana
    nextcloud --> db
    grafana --> prometheus --> exporters
    prometheus --> alerts -->|outage, full disk, old backup| discord([Discord])
    restic -->|encrypted| storage([Other disk or S3])
```

| | |
|---|---|
| **Files** | Nextcloud with MariaDB and scheduled background jobs |
| **Media** | Jellyfin |
| **Network** | AdGuard Home for DNS, Nginx Proxy Manager for routing, Tailscale for access |
| **Monitoring** | Prometheus, Grafana, Alertmanager, Uptime Kuma, three exporters |
| **Operations** | Homepage as the start page, Portainer, restic for backups |

## Tested by breaking it

Containers that start are the easy part. On every change, GitHub Actions takes an empty Ubuntu machine and:

1. **Starts the whole lab** and asks every service for an answer through the proxy.
2. **Stops Jellyfin** and waits for the Discord alert, then starts it and waits for the all-clear.
   A small stand-in receives the messages instead of Discord.
3. **Deletes every volume**, restores the backup, and compares a file, a user account and a Grafana folder
   with what was there before.
4. **Checks the exposure**: no port open on all interfaces, no route from the metrics network to the internet,
   no proxy password in the logs.

![Grafana dashboard: Jellyfin is red for a minute and a half, then green again](docs/images/grafana.png)

*From a test run. The long red band is Jellyfin being stopped on purpose; the short ones are services still starting.*

Measured on GitHub's standard Ubuntu runner on 28 December 2026:

| | |
|---|---|
| Empty machine to every service answering, image downloads included | 123–145 s |
| Service stops to alert delivered | 81–87 s, of which 60 s is a deliberate wait so that restarts stay quiet |
| All data deleted to everything restored and checked | 35–65 s, for a nearly empty Nextcloud |

The tests are short shell scripts: [`tests/stack.sh`](tests/stack.sh) and [`tests/recovery.sh`](tests/recovery.sh).

## Daily use

| Command | What it does |
|---|---|
| `./lab up` | Start everything. Safe to run again: it only adds what is missing |
| `./lab check` | Test every service, DNS and open ports |
| `./lab backup` | Encrypted snapshot, with the database and files taken together |
| `./lab schedule` | Do that every night at 03:30 |
| `./lab restore` | Go back to the last backup |
| `./lab alerts` | Send alerts to a Discord channel |
| `./lab update` | Back up first, then update |

## Problems worth knowing about

**UFW does not protect Docker ports.** Docker writes its own firewall rules, so `ports: "3000:3000"` is open to the
whole network even with `ufw default deny incoming`. Here every port is bound to one address, normally the Tailscale
one, and `./lab check` fails if a port is open on all of them.

**A backup nobody restored is a guess.** The restore runs in CI. A separate alert fires when the last good
backup is more than 26 hours old, because a scheduled job that stops running makes no noise.

**Copying a database while it is being written gives a broken copy.** Five services keep one inside their own
folder. They are paused while their snapshot
is taken, and Nextcloud goes into maintenance mode while its database and files are copied.

**Nginx Proxy Manager logs its first password.** That happens when the account comes from environment variables,
the usual way to automate it. The `lab` script creates the account through the API instead, and CI searches the log.

## Limits

- It is a single machine: when it is off, everything is off.
- Traffic inside the VPN uses plain HTTP. Tailscale encrypts it on the way, but browsers still show "not secure".
- Films and music are not in the backup, only Jellyfin's own data.
- By default backups go to a folder on the same machine. Set `BACKUP_DIR` to another disk or `RESTIC_REPOSITORY` to
  an S3 bucket before relying on them.

## More

[Architecture](ARCHITECTURE.md) · [Security](SECURITY.md) · [Services and first sign-in](SERVICES.md) · [Setup and commands](COMMANDS.md)

The first version of this lab was set up by hand in a VirtualBox machine and described in documents.
This repository is that lab rewritten as code.
