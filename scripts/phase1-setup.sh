#!/bin/bash

# Xuins Linux - Phase 1: Build Environment Setup
# Sets up the host system for LFS (Linux From Scratch) building

set -e

echo "=== Xuins Linux - Phase 1: Build Environment Setup ==="
echo "This script prepares your system for building Xuins Linux using LFS methodology."
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Please run as root or with sudo"
    echo "Usage: sudo ./phase1-setup.sh"
    exit 1
fi

# Check available disk space
echo "Checking available disk space..."
AVAILABLE_SPACE=$(df /home --output=avail | tail -1)
MINIMUM_SPACE=100000000  # 100GB in kilobytes

if [ "$AVAILABLE_SPACE" -lt "$MINIMUM_SPACE" ]; then
    echo "WARNING: Less than 100GB available in /home"
    echo "Available: $((AVAILABLE_SPACE / 1024 / 1024))GB"
    echo "Recommended: 100GB minimum, 200GB+ for comfortable building"
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted. Please free up disk space."
        exit 1
    fi
fi

# Detect distribution
echo "Detecting host distribution..."
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
    VERSION=$VERSION_ID
    echo "Host: $NAME $VERSION ($DISTRO)"
else
    echo "ERROR: Cannot detect Linux distribution"
    exit 1
fi

# Install essential packages
echo ""
echo "=== Installing essential build tools ==="

case $DISTRO in
    ubuntu|debian|pop)
        echo "Updating package lists..."
        apt-get update
        
        echo "Installing LFS essential packages..."
        apt-get install -y \
            build-essential \
            bison \
            gawk \
            texinfo \
            g++ \
            gcc \
            make \
            patch \
            wget \
            git \
            curl \
            libncurses-dev \
            libssl-dev \
            bc \
            flex \
            libelf-dev \
            dwarves \
            python3 \
            python3-pip \
            rsync \
            file \
            sudo \
            gzip \
            bzip2 \
            xz-utils \
            tar \
            cpio \
            unzip \
            pkg-config \
            gettext \
            autoconf \
            automake \
            libtool \
            m4 \
            perl \
            nasm \
            yasm \
            xorriso \
            mtools \
            grub-common \
            grub-pc-bin \
            grub-efi-amd64-bin \
            dosfstools \
            squashfs-tools \
            fakeroot \
            debootstrap \
            dpkg-dev \
            devscripts \
            quilt \
            lz4 \
            zstd \
            liblz4-tool \
            libzstd-dev \
            kmod \
            udev \
            pciutils \
            usbutils \
            lsof \
            htop \
            ncdu \
            tree \
            screen \
            tmux \
            vim \
            nano
        ;;
        
    fedora|rhel|centos)
        echo "Installing packages for Fedora/RHEL-based system..."
        dnf groupinstall -y "Development Tools"
        dnf install -y \
            bison \
            gawk \
            texinfo \
            gcc-c++ \
            make \
            patch \
            wget \
            git \
            curl \
            ncurses-devel \
            openssl-devel \
            bc \
            flex \
            elfutils-libelf-devel \
            python3 \
            python3-pip \
            rsync \
            file \
            sudo \
            gzip \
            bzip2 \
            xz \
            tar \
            cpio \
            unzip \
            pkgconfig \
            gettext \
            autoconf \
            automake \
            libtool \
            m4 \
            perl \
            nasm \
            yasm \
            xorriso \
            mtools \
            grub2 \
            grub2-efi-x64 \
            dosfstools \
            squashfs-tools \
            fakeroot \
            debootstrap \
            dpkg-dev \
            lz4 \
            zstd \
            kmod \
            pciutils \
            usbutils \
            lsof \
            htop \
            ncdu \
            tree \
            screen \
            tmux \
            vim \
            nano
        ;;
        
    arch|manjaro)
        echo "Installing packages for Arch-based system..."
        pacman -Syu --noconfirm
        pacman -S --noconfirm \
            base-devel \
            bison \
            gawk \
            texinfo \
            gcc \
            make \
            patch \
            wget \
            git \
            curl \
            ncurses \
            openssl \
            bc \
            flex \
            elfutils \
            python \
            python-pip \
            rsync \
            file \
            sudo \
            gzip \
            bzip2 \
            xz \
            tar \
            cpio \
            unzip \
            pkg-config \
            gettext \
            autoconf \
            automake \
            libtool \
            m4 \
            perl \
            nasm \
            yasm \
            libisoburn \
            mtools \
            grub \
            dosfstools \
            squashfs-tools \
            fakeroot \
            debootstrap \
            dpkg-dev \
            devscripts \
            quilt \
            lz4 \
            zstd \
            kmod \
            pciutils \
            usbutils \
            lsof \
            htop \
            ncdu \
            tree \
            screen \
            tmux \
            vim \
            nano
        ;;
        
    *)
        echo "WARNING: Unsupported distribution: $DISTRO"
        echo "You'll need to manually install the LFS essential packages:"
        echo "- All development tools (gcc, make, binutils, etc.)"
        echo "- Text processing tools (bison, gawk, texinfo)"
        echo "- Build utilities (patch, wget, git, curl)"
        echo "- Library development packages"
        echo "- ISO creation tools"
        read -p "Continue with manual package installation? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Aborted. Please install packages manually."
            exit 1
        fi
        ;;
esac

# Create build environment structure
echo ""
echo "=== Creating Xuins build structure ==="

XUINS_DIR="/home/user/xuins"
BUILD_DIR="$XUINS_DIR/build"
SOURCES_DIR="$BUILD_DIR/sources"
TOOLS_DIR="$BUILD_DIR/tools"
LOGS_DIR="$XUINS_DIR/logs"

mkdir -p "$SOURCES_DIR" "$TOOLS_DIR" "$LOGS_DIR"
mkdir -p "$XUINS_DIR"/{configs,packages,iso,kernel,scripts,docs}

# Set up build user (if not already exists)
echo "Setting up build user..."
if ! id "xuinsbuild" &>/dev/null; then
    useradd -m -s /bin/bash xuinsbuild
    echo "xuinsbuild user created"
else
    echo "xuinsbuild user already exists"
fi

# Set up sudo for build user
echo "xuinsbuild ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/xuinsbuild
chmod 440 /etc/sudoers.d/xuinsbuild

# Set permissions
chown -R xuinsbuild:xuinsbuild "$XUINS_DIR"
chmod 755 "$XUINS_DIR"

# Create environment setup script
cat > "$BUILD_DIR/env.sh" << 'EOF'
#!/bin/bash
# Xuins Build Environment

export XUINS_ROOT="/home/user/xuins"
export XUINS_BUILD="$XUINS_ROOT/build"
export XUINS_SOURCES="$XUINS_BUILD/sources"
export XUINS_TOOLS="$XUINS_BUILD/tools"
export XUINS_LOGS="$XUINS_ROOT/logs"

export MAKEFLAGS="-j$(nproc)"
export PATH="$XUINS_TOOLS/bin:/bin:/usr/bin"
export LC_ALL=POSIX

# Build variables
export XUINS_TARGET="x86_64-xuins-linux-gnu"
export XUINS_ARCH="x86_64"
export XUINS_VENDOR="xuins"
export BUILD64="-m64"

echo "Xuins build environment loaded"
echo "Build directory: $XUINS_BUILD"
echo "Sources: $XUINS_SOURCES"
echo "Tools: $XUINS_TOOLS"
EOF

chmod +x "$BUILD_DIR/env.sh"
chown xuinsbuild:xuinsbuild "$BUILD_DIR/env.sh"

# Create download script for LFS packages
cat > "$SCRIPTS_DIR/download-lfs-sources.sh" << 'EOF'
#!/bin/bash
# Download LFS packages for Xuins

set -e

source /home/user/xuins/build/env.sh

echo "Downloading LFS package sources..."
cd "$XUINS_SOURCES"

# LFS package URLs (using latest stable versions)
PACKAGES=(
    "https://www.kernel.org/pub/linux/kernel/v6.x/linux-6.6.30.tar.xz"
    "https://ftp.gnu.org/gnu/glibc/glibc-2.39.tar.xz"
    "https://ftp.gnu.org/gnu/gcc/gcc-13.2.0/gcc-13.2.0.tar.xz"
    "https://ftp.gnu.org/gnu/binutils/binutils-2.42.tar.xz"
    "https://ftp.gnu.org/gnu/coreutils/coreutils-9.4.tar.xz"
    "https://www.zlib.net/zlib-1.3.1.tar.gz"
    "https://sourceware.org/pub/bzip2/bzip2-1.0.8.tar.gz"
    "https://tukaani.org/xz/xz-5.6.2.tar.xz"
    "https://github.com/facebook/zstd/releases/download/v1.5.6/zstd-1.5.6.tar.gz"
    "https://ftp.gnu.org/gnu/ncurses/ncurses-6.5.tar.gz"
    "https://ftp.gnu.org/gnu/bash/bash-5.2.26.tar.gz"
    "https://ftp.gnu.org/gnu/sed/sed-4.9.tar.xz"
    "https://ftp.gnu.org/gnu/grep/grep-3.11.tar.xz"
    "https://ftp.gnu.org/gnu/gawk/gawk-5.3.0.tar.xz"
    "https://ftp.gnu.org/gnu/findutils/findutils-4.10.0.tar.xz"
    "https://ftp.gnu.org/gnu/tar/tar-1.35.tar.xz"
    "https://ftp.gnu.org/gnu/make/make-4.4.1.tar.gz"
    "https://ftp.gnu.org/gnu/patch/patch-2.7.6.tar.xz"
    "https://ftp.gnu.org/gnu/diffutils/diffutils-3.10.tar.xz"
    "https://ftp.gnu.org/gnu/texinfo/texinfo-7.1.tar.xz"
)

echo "Creating download directory..."
mkdir -p downloads
cd downloads

for url in "${PACKAGES[@]}"; do
    filename=$(basename "$url")
    echo "Downloading $filename..."
    wget -q --show-progress -c "$url"
    
    # Verify download
    if [ -f "$filename" ]; then
        echo "  ✓ $filename"
    else
        echo "  ✗ Failed to download $filename"
        exit 1
    fi
done

echo "All LFS sources downloaded to $XUINS_SOURCES/downloads/"
EOF

chmod +x "$SCRIPTS_DIR/download-lfs-sources.sh"
chown xuinsbuild:xuinsbuild "$SCRIPTS_DIR/download-lfs-sources.sh"

echo ""
echo "=== Phase 1 Setup Complete! ==="
echo ""
echo "Next steps:"
echo "1. Switch to build user: sudo -u xuinsbuild bash"
echo "2. Source environment: source /home/user/xuins/build/env.sh"
echo "3. Download LFS sources: ./scripts/download-lfs-sources.sh"
echo "4. Begin Phase 2: Building cross-compilation toolchain"
echo ""
echo "Important directories:"
echo "  Build root: /home/user/xuins"
echo "  Sources:    /home/user/xuins/build/sources"
echo "  Tools:      /home/user/xuins/build/tools"
echo "  Logs:       /home/user/xuins/logs"
echo ""
echo "Note: The actual LFS build will take several hours to days depending on"
echo "your system performance. Ensure you have stable power and internet."