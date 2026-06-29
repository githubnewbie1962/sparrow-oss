# Sparrow Architecture

## Overview

Sparrow is a reproducible Ubuntu desktop workstation running inside Docker on macOS.

Rather than using a traditional virtual machine, Sparrow combines Docker, Colima and XRDP to provide a lightweight Linux desktop that integrates closely with the host operating system while remaining entirely reproducible.

The project aims to make rebuilding a complete Linux development environment as simple as rebuilding a Docker image.

---

# Design Philosophy

Sparrow is guided by a small number of core principles.

## Reproducibility

A Sparrow workstation should be rebuildable from source with minimal manual configuration.

The Docker image contains the operating system, desktop environment, development tools and applications.

Persistent user data is deliberately separated from the image.

---

## Separation of Code and State

The repository contains only software and configuration.

User state (mail, browser profiles, SSH host keys, etc.) is stored outside the image in persistent Docker volumes or bind-mounted directories.

Destroying the container should never destroy the user's data.

---

## Native macOS Integration

Sparrow is intended to complement macOS rather than replace it.

Shared host directories provide transparent access to macOS documents.

The Linux desktop is accessed using Microsoft Remote Desktop via XRDP.

The Linux environment behaves as a dedicated workstation while remaining tightly integrated with the host.

---

## Daily Driver

Sparrow is designed to be suitable for everyday use.

Development tools, browsers, mail clients and desktop applications are installed as part of the base image so that every rebuild produces a fully usable workstation.

---

# High-Level Architecture

```
                 macOS Host
                      │
              Microsoft Remote Desktop
                      │
                   XRDP Server
                      │
               XFCE Desktop Session
                      │
              Ubuntu 24.04 Container
                      │
      Persistent Home / Configuration
                      │
           Shared macOS Directories
```

---

# Components

## Docker

Docker provides containerisation.

The image defines the complete Linux operating system and installed software.

---

## Colima

Colima provides the lightweight Linux virtualisation layer on macOS.

It replaces Docker Desktop while remaining fully compatible with the Docker CLI.

---

## Ubuntu 24.04

Ubuntu provides the operating system.

A standard Ubuntu LTS release was chosen for stability, package availability and long-term support.

---

## XRDP

XRDP provides remote graphical access.

Using Microsoft Remote Desktop allows Sparrow to feel like a native desktop rather than a browser-based environment.

---

## XFCE

XFCE provides the desktop environment.

It was selected because it is lightweight, stable and performs well inside remote desktop sessions.

---

# Persistent Data

The container itself is disposable.

Persistent information is stored outside the image.

Examples include:

* Linux home directory
* SSH host keys
* XRDP certificates
* Browser profiles
* Evolution configuration
* Shell history
* User configuration files

Rebuilding the Docker image should preserve all of this data.

---

# Runtime Initialisation

Container startup is handled by `start-sparrow.sh`.

Its responsibilities include:

* restoring SSH host keys
* configuring the runtime environment
* initialising the user's home directory
* configuring desktop defaults
* starting background services
* launching XRDP

This keeps the Docker image static while allowing runtime configuration.

---

# Security

Sensitive information is intentionally excluded from Git.

Examples include:

* passwords
* `.env`
* SSH private keys
* browser profiles
* Evolution data
* GNOME keyrings
* runtime secrets

Secrets are supplied at runtime rather than baked into the image.

---

# Desktop Applications

Current core applications include:

* Firefox
* Evolution
* Dolphin
* Seahorse
* Evince
* File Roller
* XFCE Terminal

Additional developer tooling is installed as part of the base image.

---

# Development Environment

The default development environment includes:

* Git
* Clang/LLVM
* GCC
* CMake
* GDB
* Vim
* tmux
* Zsh
* Atuin
* Modern command-line utilities

The intention is to provide a complete Linux development workstation immediately after build.

---

# Future Direction

The long-term goal is to make Sparrow installable on a new Mac using only a few commands.

Ultimately, a user should be able to clone the repository, execute a bootstrap script, and obtain a fully configured Linux workstation with minimal manual intervention.

As the project evolves, personal assumptions (usernames, directory layouts and host-specific paths) will be replaced with configurable defaults, making Sparrow suitable for wider public use while retaining its reproducibility.

