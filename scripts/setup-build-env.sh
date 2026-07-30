#!/bin/bash

# Xuins Linux Build Environment Setup
# This script sets up a clean build environment for creating Xuins Linux

set -e

echo "=== Setting up Xuins Linux Build Environment ==="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

# Detect distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
else
    echo "Cannot detect Linux distribution"
    exit 1
fi

echo "Detected distribution: $DISTRO"

# Install required packages based on distribution
case $DISTRO in
    ubuntu|debian|pop)
        echo "Installing packages for Debian-based system..."
        apt-get update
        apt-get install -y \
            build-essential \
            git \
            curl \
            wget \
            libncurses-dev \
            libssl-dev \
            bc \
            flex \
            bison \
            libelf-dev \
            xorriso \
            mtools \
            squashfs-tools \
            grub-common \
            grub-pc-bin \
            grub-efi-amd64-bin \
            dosfstools \
            fakeroot \
            cpio \
            rsync \
            lz4 \
            zstd \
            gcc \
            g++ \
            make \
            patch \
            python3 \
            python3-pip \
            unzip \
            tar \
            gzip \
            bzip2 \
            xz-utils
        ;;
    arch|manjaro)
        echo "Installing packages for Arch-based system..."
        pacman -Syu --noconfirm
        pacman -S --noconfirm \
            base-devel \
            git \
            curl \
            wget \
            ncurses \
            openssl \
            bc \
            flex \
            bison \
            elfutils \
            libisoburn \
            mtools \
            squashfs-tools \
            grub \
            dosfstools \
            fakeroot \
            cpio \
            rsync \
            lz4 \
            zstd \
            gcc \
            make \
            patch \
            python \
            python-pip \
            unzip \
            tar \
            gzip \
            bzip2 \
            xz
        ;;
    fedora|rhel|centos)
        echo "Installing packages for Fedora/RHEL-based system..."
        dnf groupinstall -y "Development Tools"
        dnf install -y \
            git \
            curl \
            wget \
            ncurses-devel \
            openssl-devel \
            bc \
            flex \
            bison \
            elfutils-libelf-devel \
            xorriso \
            mtools \
            squashfs-tools \
            grub2-efi-x64 \
            grub2-pc \
            dosfstools \
            fakeroot \
            cpio \
            rsync \
            lz4 \
            zstd \
            patch \
            python3 \
            python3-pip \
            unzip \
            tar \
            gzip \
            bzip2 \
            xz
        ;;
    *)
        echo "Unsupported distribution: $DISTRO"
        echo "Please manually install the required build tools:"
        echo "- build-essential / base-devel"
        echo "- git, curl, wget"
        echo "- kernel build tools (ncurses, openssl, bc, flex, bison)"
        echo "- ISO creation tools (xorriso, mtools, squashfs-tools)"
        echo "- boot tools (grub, dosfstools)"
        echo "- compression tools (lz4, zstd, gzip, bzip2, xz)"
        exit 1
        ;;
esac

echo "=== Installing additional tools ==="

# Install mkinitcpio (Arch-specific, useful for our build)
if ! command -v mkinitcpio &> /dev/null; then
    echo "mkinitcpio not found, attempting to install..."
    if [ "$DISTRO" = "ubuntu" ] || [ "$DISTRO" = "debian" ]; then
        # For Debian/Ubuntu, we'll need to build from source or use alternative
        echo "mkinitcpio is Arch-specific. We'll use alternative initramfs tools."
    fi
fi

# Create directory structure
echo "=== Creating Xuins directory structure ==="
mkdir -p /home/user/xuins/{build,configs,packages,iso,kernel,scripts,docs,logs}

# Set permissions
chown -R $SUDO_USER:$SUDO_USER /home/user/xuins

echo "=== Build environment setup complete! ==="
echo ""
echo "Next steps:"
echo "1. Review the architecture documentation in docs/ARCHITECTURE.md"
echo "2. Plan kernel configuration with required drivers"
echo "3. Begin building base system components"
echo ""
echo "Estimated disk space required: 50GB+"
echo "Recommended: 100GB free space for comfortable development"