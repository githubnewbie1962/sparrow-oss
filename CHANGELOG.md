# Changelog

All notable changes to Sparrow are documented in this file.

This project loosely follows the principles of *Keep a Changelog* and Semantic Versioning where practical.

---

# [Unreleased]

## Added

* MIT license.
* Public architecture documentation.
* `.env.example` for first-time setup.

## Changed

* Refactored runtime configuration to remove hard-coded user paths.
* Parameterised the default user account.
* Generalised the Docker image for public use.
* Standardised on US English locale and keyboard defaults.
* Simplified the default Docker Compose configuration.
* Removed host-specific assumptions from the base installation.

## Removed

* Personal workstation customisations from the default image.
* Host-specific bind mounts.
* Personal desktop applications from the default installation.
* Personal shell-history integration from the default installation.

---

# [0.5.0] - 2026-06-28

## Added

* Automatic desktop wallpaper management.
* Evolution mail client.
* Dolphin file manager.
* Seahorse key management.
* Persistent SSH host keys.
* Runtime configuration via `.env`.
* Automatic unattended package upgrades.
* Modern command-line utilities.
* LLVM/Clang toolchain.
* Atuin shell history integration.

## Changed

* Refactored runtime initialisation.
* Improved XRDP configuration.
* Standardised compiler configuration.
* Improved shell initialisation.
* Enhanced Docker configuration.

## Fixed

* XRDP login issues.
* SSH host key persistence.
* Desktop startup issues.
* Keyboard configuration.
* GNOME Keyring integration.
* Google Calendar authentication.
* Desktop application registration.

---

# [0.2.0] - 2026-06-25

## Added

* Sparrow-specific Zsh configuration.
* Modern command-line utilities.
* Oh My Zsh support.
* Improved Docker image organisation.

## Changed

* Simplified runtime configuration.
* Improved Git configuration handling.
* Reorganised the Dockerfile.

## Fixed

* Password handling.
* Git configuration issues.
* Startup permission problems.

---

# [0.1.0] - 2026-06-25

## Added

* Initial Ubuntu 24.04 image.
* Docker Compose configuration.
* XFCE desktop.
* XRDP.
* OpenSSH.
* Persistent home directory.
* Development toolchain.
* Firefox.
* Project documentation.
* Git repository.

