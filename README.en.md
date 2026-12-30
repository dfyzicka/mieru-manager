![Mieru Manager](docs/assets/cover.png)

# Mieru Manager

[Русский](README.md) · **English** · [Troubleshooting](docs/troubleshooting.md#english) · [GPLv3](LICENSE)

An independent command-line manager for one [Mieru](https://github.com/enfein/mieru) server in Docker. Build the server, provision a login per device and display a share link or QR code over SSH. The menu and prompts are in Russian. The commands below work directly.

## Quick start

Use Ubuntu or Debian with Git, Docker Engine, Bash, Python 3.9+ and sudo. The default port is **35443/TCP** on all interfaces.

```bash
git clone https://github.com/dfyzicka/mieru-manager.git
```

```bash
cd mieru-manager
```

<details>
<summary>Optional SHA-256 check before installation</summary>

```bash
sha256sum -c SHA256SUMS
```

Expect `mieru.sh: OK`. If it fails, stop and inspect the file.

</details>

```bash
sudo bash ./mieru.sh install
```

Once you see `RUNNING`, open the menu.

```bash
sudo mieru
```

<details>
<summary>Install with a custom address or port</summary>

Use this instead of the default install command. Replace the hostname, port (1025–65535) and login.

```bash
sudo bash ./mieru.sh install vpn.example.com 35443 phone
```

</details>

<details>
<summary>Dependencies, defaults and help</summary>

Run outside `/opt/mieru`. The build needs GitHub and registry access. The script installs missing `qrencode` via apt, detects IPv4 via ipify or icanhazip and creates login `mieru` with a random password. Review your provider firewall and [Docker port filtering](https://docs.docker.com/engine/network/packet-filtering-firewalls/). UFW settings are unchanged.

Help without root

```bash
bash mieru.sh --help
```

Check Docker

```bash
sudo docker info
```

</details>

## Connect a phone

Check the server address.

```bash
sudo mieru ip
```

Scan the QR code in a client that supports `mierus://`.

```bash
sudo mieru qr
```

Or copy the import link.

```bash
sudo mieru link
```

**The link and QR code contain a password.** Keep both private. Test over mobile data.

## Command reference

Choose a menu number. If `mieru` is outside your PATH, use the full path.

```bash
sudo /usr/local/sbin/mieru
```

![Menu and address commands](docs/assets/menu.svg)

<details>
<summary>Status, usage and restart</summary>

Server status

```bash
sudo mieru status
```

Usage by user

```bash
sudo mieru stats
```

Restart and disconnect clients

```bash
sudo mieru restart
```

</details>

<details>
<summary>Users and device profiles</summary>

User changes restart the container. The final login cannot be deleted. First-user exports are stored in `/opt/mieru` as `client.json`, `connection.txt` and `clash-mieru.yaml`.

List logins

```bash
sudo mieru users
```

Add a laptop login

```bash
sudo mieru add laptop
```

Get the link

```bash
sudo mieru link laptop
```

Show the QR code

```bash
sudo mieru qr laptop
```

Revoke access after typing `DELETE`

```bash
sudo mieru delete laptop
```

</details>

<details>
<summary>Option 11 — IPv4 or hostname</summary>

Choose one option. Only generated profiles change. Point the DNS A record to your server and update each device. If clients retain the hostname, future IP changes only require updating DNS and waiting for caches to expire. `ip auto` replaces the hostname.

Open address settings

```bash
sudo mieru address
```

Detect IPv4 once

```bash
sudo mieru ip auto
```

Replace the example IPv4

```bash
sudo mieru ip 203.0.113.10
```

Replace the example hostname

```bash
sudo mieru domain vpn.example.com
```

</details>

## Maintenance

To rebuild the server while keeping users, port, address and metrics, run

```bash
sudo mieru update
```

<details>
<summary>Upgrade the manager</summary>

Get the latest code inside the cloned repository.

```bash
git pull --ff-only
```

For a menu-only upgrade without restarting the server, run

```bash
sudo bash ./mieru.sh menu-install
```

Alternatively, upgrade the manager and server together.

```bash
sudo bash ./mieru.sh update
```

</details>

<details>
<summary>Reset or remove the deployment</summary>

**Reset** replaces credentials and metrics after you type `RESET`. It keeps the address but defaults to port 35443 and login `mieru`. Back up first.

```bash
sudo bash ./mieru.sh reset
```

**Removal** deletes the server, configuration, volume and menu after you type `REMOVE`.

```bash
sudo mieru remove
```

</details>

The manager tests a temporary container before switching to the latest stable upstream release if its tag matches v3.x.y. Expect brief downtime. Rollback is best effort.

[Backup and troubleshooting](docs/troubleshooting.md#english) · [Security](SECURITY.md) · [Tests and contributions](CONTRIBUTING.md)

The offline checks simulate Docker and GitHub. They do not prove connectivity or client compatibility.

Copyright 2026 Mieru Manager contributors. [GNU GPL version 3 only](LICENSE), without warranty. Upstream Mieru sources and images are downloaded separately.
