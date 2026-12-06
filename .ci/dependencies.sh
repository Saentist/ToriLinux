
#!/bin/bash
set -euo pipefail

export LC_ALL=C

echo "==> Initializing pacman keyring"
pacman-key --init
pacman-key --populate archlinux

echo "==> Updating Arch Linux keyring"
pacman -Sy --noconfirm --needed archlinux-keyring

echo "==> Upgrading system"
pacman -Su --noconfirm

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

echo "==> Dependency installation successful"
