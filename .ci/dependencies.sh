#!/bin/bash
set -euo pipefail

export LC_ALL=C

# Initialize pacman keyring
pacman-key --init
pacman-key --populate archlinux

# Refresh signatures of known Arch maintainers
pacman-key --refresh-keys

# Update Arch Linux keyring first
pacman -Sy --noconfirm --needed archlinux-keyring

# Complete system upgrade
pacman -Su --noconfirm

# Install project dependencies
# Keep the original package list here.
pacman -S --needed --noconfirm
