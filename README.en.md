![Mieru Manager](docs/assets/cover.png)

# Mieru Manager

[Русский](README.md) · **English** · [Troubleshooting](docs/troubleshooting.md#english) · [GPLv3](LICENSE)

An independent command-line manager for one [Mieru](https://github.com/enfein/mieru) server in Docker. Build the server, provision a login per device and display a share link or QR code over SSH. The menu and prompts are in Russian. The commands below work directly.

## Install

Use Ubuntu or Debian with Bash, Python 3.9+, Git, a local Docker Engine and sudo. The build needs network access to GitHub, container registries and build dependencies. The manager installs missing `qrencode` through apt. Only one TCP port is supported.

Download **Code → Download ZIP** and extract it outside `/opt/mieru`. From the extracted directory, review the code before granting root access.

```bash
less mieru.sh
sha256sum -c SHA256SUMS
bash mieru.sh --help
sudo docker info
```

Docker publishes the selected TCP port on all interfaces. Review your provider firewall and [Docker port filtering](https://docs.docker.com/engine/network/packet-filtering-firewalls/) first. The script does not change UFW.

Choose one installation method. The default uses ipify or icanhazip to detect the outbound IPv4, TCP 35443 and login `mieru`.

```bash
sudo bash ./mieru.sh install
# Alternatively, replace the example hostname and uncomment the next line.
# sudo bash ./mieru.sh install vpn.example.com 35443 phone
sudo mieru status
sudo mieru ip
```

After `RUNNING`, check the advertised address. Scan `sudo mieru qr` or import `sudo mieru link` into a client supporting `mierus://`. Test from a separate network. **Both outputs contain a password.**

## Command reference

![Russian terminal menu and address commands](docs/assets/menu.svg)

Run `sudo mieru` for the menu or use `sudo /usr/local/sbin/mieru` if it is outside your PATH.

| Menu | Command | Purpose |
|---|---|---|
| 1 | `sudo mieru status` | Show image, endpoint and RPC status |
| 2–3 | `sudo mieru link phone`, `sudo mieru qr phone` | Export a named profile |
| 4 | `sudo mieru users` | List logins |
| 5–6 | `sudo mieru add phone`, `sudo mieru delete phone` | Create or revoke access. Confirm deletion with DELETE |
| 7–8 | `sudo mieru stats`, `sudo mieru restart` | View usage or restart the container |
| 9 | `sudo mieru update` | Rebuild with the installed manager, preserving users, endpoint, port and metrics volume |
| 10 | `sudo mieru remove` | Confirm with REMOVE to delete the deployment, data and menu |
| 11 | `sudo mieru address` | Change the advertised address |

Adding or deleting users restarts the server. You cannot delete the final user. The first user's exports live in `/opt/mieru` as `client.json`, `clash-mieru.yaml` and `connection.txt`. Keep that directory private.

## Change addresses

Run `sudo mieru ip` to inspect the saved address. Pick one command below. Enter **y** to confirm. Example addresses must be replaced with yours.

```bash
sudo mieru ip auto
sudo mieru ip 203.0.113.10
sudo mieru domain vpn.example.com
```

Auto-detection is a one-time lookup and replaces a stored domain. Check the result against the public IP assigned to your VPS. Changes affect generated profiles only. Update client devices separately. If using a hostname, manage the A record with your DNS provider. Clients retaining the hostname can reconnect after DNS caches expire.

## Maintenance

From a newly downloaded copy, run `sudo bash ./mieru.sh menu-install` to replace only the manager on a recognized installation. Use `sudo bash ./mieru.sh update` to upgrade both. The script checks out the latest stable upstream tag if it matches v3.x.y and tests a temporary container before switching. Expect brief downtime. Rollback is best effort.

**Destructive operation:** `sudo bash ./mieru.sh reset` requires RESET and replaces all credentials and metrics. It keeps the address but defaults to port 35443 and login mieru. Back up first.

[Backup and troubleshooting](docs/troubleshooting.md#english) · [Security](SECURITY.md) · [Tests and contributions](CONTRIBUTING.md)

The offline checks simulate Docker and GitHub. They do not prove connectivity or client compatibility.

Copyright 2026 Mieru Manager contributors. [GNU GPL version 3 only](LICENSE), without warranty. Upstream Mieru sources and images are downloaded separately.
