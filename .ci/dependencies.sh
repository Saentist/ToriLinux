#!/bin/bash
set -euo pipefail

export LC_ALL=C

echo "==> Initializing pacman keyring"
pacman-key --init
pacman-key --populate archlinux

echo "==> Refreshing repository databases and updating keyring"
pacman -Syy --noconfirm archlinux-keyring

echo "==> Performing full system upgrade"
pacman -Syyu --noconfirm

echo "==> Installing ToriLinux dependencies"
pacman -S --needed --noconfirm \
    archiso \
    patch \
    rdfind \
    git \
    python \
    python-jinja \
    python-pip \
    base-devel \
    rsync \
    squashfs-tools \
    dosfstools \
    e2fsprogs \
    mtools \
    grub \
    syslinux

echo "==> Checking required commands"

for cmd in patch rdfind git python mkarchiso rsync mksquashfs; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Missing dependency: $cmd"
        exit 1
    fi
done

echo "==> Checking Python Jinja2"
python -c "import jinja2; print('Jinja2:', jinja2.__version__)"

echo "==> Checking Arch Linux keyring"
pacman -Q archlinux-keyring

echo "==> Checking repository package versions"
pacman -Si desktop-file-utils libxkbcommon json-glib

echo "==> Dependency installation successful"
