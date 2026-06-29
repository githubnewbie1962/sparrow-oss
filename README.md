# Sparrow OSS

> A lightweight, reproducible Ubuntu desktop workstation running inside Docker.

Sparrow provides a persistent Linux desktop environment for developers, system administrators and Linux enthusiasts.  Unlike disposable development containers, Sparrow is designed to behave like a permanent workstation while remaining reproducible from source.

This is the public OSS version of Sparrow.  It does not include private runtime data, private configuration, credentials, browser profiles, SSH keys or personal files.

---

## Features

* Ubuntu 24.04 LTS
* XFCE desktop environment
* XRDP remote desktop access
* OpenSSH server
* Firefox web browser
* GCC, Clang and CMake
* Git and Vim
* Bash as the default shell
* Persistent home directory
* Persistent SSH host keys
* Automatic security updates
* Passwordless sudo
* Reproducible Docker-based deployment
* Configurable username, password, ports, CPU limit and memory limit

---

## Philosophy

Sparrow is built around a few simple principles.

### Reproducibility

Every Sparrow installation should be rebuildable from the repository.

The Docker image defines the operating system, installed software and system configuration.

Personal data never forms part of the image.

---

### Separation of Code and Data

Configuration belongs in Git.

User data belongs in persistent storage.

Destroying the container should never destroy:

* user files
* SSH keys
* desktop configuration
* shell history
* application data

---

### Simplicity

The Dockerfile is intentionally organised into clearly documented sections.

Each component has a single responsibility.

Runtime configuration is performed by a startup script rather than baking machine-specific settings into the image.

---

## Architecture

```text
Host operating system
   │
Docker Desktop or Colima
   │
Docker Compose
   │
Ubuntu 24.04 container
   │
XRDP + OpenSSH
   │
XFCE desktop
```

Persistent data is stored outside the container in `data-oss/`.

---

## Requirements

You need a working Docker environment before running Sparrow.

Minimum requirements:

* Docker Engine or Docker Desktop
* Docker Compose V2, using the `docker compose` command
* A Remote Desktop client
* Approximately 4 GB RAM
* Approximately 10 GB free disk space

### macOS option 1: Docker Desktop

Install Docker Desktop for Mac, start it, and check that Docker and Compose work:

```bash
docker version
docker compose version
```

### macOS option 2: Colima

Colima can be used instead of Docker Desktop.

Install Colima, the Docker CLI and the Docker Compose plugin:

```bash
brew install colima docker docker-compose
```

Set up the Docker Compose CLI plugin:

```bash
mkdir -p ~/.docker/cli-plugins
ln -sfn "$(brew --prefix)/opt/docker-compose/bin/docker-compose" ~/.docker/cli-plugins/docker-compose
```

Start Colima:

```bash
colima start --cpu 2 --memory 4
```

Check that Docker and Compose work:

```bash
docker version
docker compose version
```

### Linux

Install Docker Engine and the Docker Compose plugin using your distribution’s package manager.

Check that Docker and Compose work:

```bash
docker version
docker compose version
```

### Windows

Use Docker Desktop with WSL2 enabled.

---

## Quick Start

Clone the repository:

```bash
git clone <repository-url>
cd sparrow
```

Copy the example environment file:

```bash
cp .env.example .env
```

Edit `.env` before first launch:

```bash
nano .env
```

At minimum, change the password:

```env
SPARROW_PASSWORD=change-me
```

Do not expose Sparrow to an untrusted network while using the default password.

Build and start Sparrow:

```bash
docker compose up -d --build
```

Check that the container is running:

```bash
docker compose ps
```

View recent logs:

```bash
docker logs sparrow-oss --tail 100
```

---

## Connecting

### Remote Desktop

Connect with an RDP client.

```text
Host: localhost
Port: 3390
```

Use the username and password from `.env`.

On macOS, Microsoft Remote Desktop can be used.  On Linux, Remmina or another RDP client can be used.  On Windows, the built-in Remote Desktop client can be used.

### SSH

```bash
ssh -p 2223 sparrow@localhost
```

Use the password set in `.env`.

The default username is:

```text
sparrow
```

The username can be changed in `.env` before first launch:

```env
SPARROW_USER=sparrow
```

---

## Default Ports

By default, Sparrow exposes:

| Service | Host port | Container port |
| ------- | --------: | -------------: |
| SSH     |      2223 |             22 |
| RDP     |      3390 |           3389 |

Ports can be changed in `.env`:

```env
SPARROW_SSH_PORT=2223
SPARROW_RDP_PORT=3390
```

If a port is already in use, change the host-side port in `.env` and recreate the container.

---

## Configuration

Runtime configuration is provided through `.env`.

The repository includes `.env.example` containing the default values required for a new installation.

Common settings:

```env
SPARROW_USER=sparrow
SPARROW_PASSWORD=change-me
SPARROW_SSH_PORT=2223
SPARROW_RDP_PORT=3390
SPARROW_CPUS=2
SPARROW_MEMORY=4g
SPARROW_SHELL=/bin/bash
```

After changing `.env`, recreate the container:

```bash
docker compose down
docker compose up -d
```

---

## Persistent Data

Sparrow stores runtime data locally under:

```text
data-oss/
```

Important persistent paths include:

```text
data-oss/home
data-oss/xrdp
data-oss/ssh_host
```

These directories are ignored by Git and excluded from Docker build context.

Do not commit `data-oss/`.

---

## Updating

After pulling changes:

```bash
git pull
docker compose down
docker compose up -d --build
```

Ubuntu packages can also be updated inside the container in the usual way:

```bash
sudo apt update
sudo apt upgrade
```

---

## Stopping and Starting

Stop Sparrow:

```bash
docker compose down
```

Start Sparrow again:

```bash
docker compose up -d
```

Rebuild Sparrow:

```bash
docker compose down
docker compose build
docker compose up -d
```

---

## Troubleshooting

### Port already allocated

If you see an error such as:

```text
Bind for 0.0.0.0:2223 failed: port is already allocated
```

another container or process is already using that port.

Check running containers:

```bash
docker ps --format 'table {{.Names}}\t{{.Ports}}'
```

Either stop the conflicting container or change the port in `.env`.

For example:

```env
SPARROW_SSH_PORT=2224
SPARROW_RDP_PORT=3391
```

Then restart:

```bash
docker compose down
docker compose up -d
```

### Colima is not running

If Docker commands fail on macOS when using Colima, start Colima:

```bash
colima start --cpu 2 --memory 4
```

Then retry:

```bash
docker compose ps
```

### Docker Compose is not found with Colima

If `docker compose` is not recognised after installing Colima, make sure the Docker Compose plugin is installed and linked:

```bash
brew install docker-compose
mkdir -p ~/.docker/cli-plugins
ln -sfn "$(brew --prefix)/opt/docker-compose/bin/docker-compose" ~/.docker/cli-plugins/docker-compose
docker compose version
```

### Permission problems in the home directory

If you change `SPARROW_USER` after the container has already created `data-oss/home`, permissions may no longer match.

During testing, the simplest fix is to stop Sparrow and remove the local runtime data:

```bash
docker compose down
rm -rf data-oss
docker compose up -d
```

This deletes the container’s persistent home directory.

### Duplicate Docker Compose files

This OSS version expects:

```text
docker-compose.yml
```

There should not also be a `docker-compose.yaml` file.  If both exist, Docker Compose may warn that it found multiple supported config files.

---

## Project Layout

```text
Dockerfile
docker-compose.yml
start-sparrow.sh

config/
docs/
scripts/

.env.example
.gitignore
.dockerignore
README.md
CHANGELOG.md
LICENSE
```

Runtime data is created locally in:

```text
data-oss/
```

`data-oss/` is intentionally not part of the repository.

---

## Security Notes

* Change the default password before use.
* Do not expose SSH or RDP directly to the public internet.
* Treat `data-oss/` as private runtime data.
* Do not commit `.env`.
* Do not commit SSH keys, browser profiles, mail databases or other runtime files.
* Use a firewall, VPN or SSH tunnel if remote access is required.

---

## Release Audit

This repository includes an audit helper:

```bash
./scripts/oss-release-audit.sh
```

Run it before publishing or tagging a release.

The audit checks for common release mistakes such as tracked secrets, tracked runtime data, unsafe Docker context patterns and sensitive-looking strings.

---

## Roadmap

Planned work includes:

* Optional desktop components
* Optional developer tool bundles
* Bootstrap installer
* Improved documentation
* CI builds
* Automated testing
* Architecture diagrams
* Optional VS Code support

---

## Contributing

Bug reports, suggestions and pull requests are welcome.

Please keep commits focused on a single logical change and ensure the project remains reproducible.

---

## License

Released under the MIT License.

