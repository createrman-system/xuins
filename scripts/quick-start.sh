#!/bin/bash

# Xuins Linux Quick Start
# Alternative approach: Build from Debian minimal + customize

set -e

echo "=== Xuins Linux Quick Start ==="
echo "This script sets up a more practical development approach for Xuins."
echo "Instead of full LFS, we'll customize a minimal Debian base."
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

echo "Step 1: Installing required tools..."
apt-get update
apt-get install -y \
    debootstrap \
    squashfs-tools \
    genisoimage \
    xorriso \
    grub-pc-bin \
    grub-efi-amd64-bin \
    mtools \
    dosfstools \
    gdisk \
    kpartx \
    qemu-utils \
    live-build \
    git \
    curl \
    wget

echo "Step 2: Creating Xuins base directory..."
XUINS_DIR="/home/user/xuins"
mkdir -p $XUINS_DIR/{build,configs,overlay,iso,custom-packages}

echo "Step 3: Building minimal Debian base..."
cd $XUINS_DIR/build

# Create minimal Debian system (without recommends)
debootstrap \
    --variant=minbase \
    --include=systemd,systemd-sysv,dbus,linux-image-amd64,grub-pc,grub-efi-amd64 \
    bullseye \
    chroot \
    http://deb.debian.org/debian

echo "Step 4: Setting up basic system..."
# Copy basic configurations
cp -r $XUINS_DIR/configs/* chroot/etc/ 2>/dev/null || true

echo "Step 5: Creating Xuins customization script..."
cat > chroot/root/xuins-setup.sh << 'EOF'
#!/bin/bash
# Xuins customization script (run inside chroot)

set -e

echo "=== Customizing Xuins System ==="

# Set hostname
echo "xuins" > /etc/hostname

# Set up locales
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen

# Create default user
useradd -m -s /bin/bash xuins
echo "xuins:linux" | chpasswd
usermod -aG sudo xuins

# Install basic utilities
apt-get update
apt-get install -y \
    sudo \
    bash-completion \
    nano \
    vim \
    curl \
    wget \
    net-tools \
    iproute2 \
    network-manager \
    openssh-server

# Install KDE prerequisites
apt-get install -y \
    tasksel \
    aptitude

echo "KDE will be installed in the next phase"
echo "Basic system customization complete"
EOF

chmod +x chroot/root/xuins-setup.sh

echo "Step 6: Entering chroot to customize..."
chroot chroot /bin/bash /root/xuins-setup.sh

echo "Step 7: Installing KDE Plasma..."
cat > chroot/root/install-kde.sh << 'EOF'
#!/bin/bash
# Install KDE Plasma Desktop

set -e

echo "=== Installing KDE Plasma ==="

# Install KDE Plasma desktop
apt-get update
apt-get install -y \
    kde-plasma-desktop \
    sddm \
    dolphin \
    konsole \
    kate \
    firefox-esr \
    plasma-nm \
    plasma-pa \
    bluedevil \
    print-manager \
    spectacle \
    gwenview \
    okular \
    ark \
    kcolorchooser \
    kcalc \
    kfind \
    kwalletmanager

# Enable SDDM
systemctl enable sddm

# Set default desktop session
echo "[Autologin]" > /etc/sddm.conf
echo "User=xuins" >> /etc/sddm.conf
echo "Session=plasma" >> /etc/sddm.conf

echo "KDE Plasma installation complete"
EOF

chmod +x chroot/root/install-kde.sh
chroot chroot /bin/bash /root/install-kde.sh

echo "Step 8: Installing virtualization drivers..."
cat > chroot/root/install-drivers.sh << 'EOF'
#!/bin/bash
# Install VMware and VirtualBox drivers

set -e

echo "=== Installing Virtualization Drivers ==="

# VMware open-vm-tools
apt-get install -y \
    open-vm-tools \
    open-vm-tools-desktop

# VirtualBox Guest Additions
apt-get install -y \
    virtualbox-guest-dkms \
    virtualbox-guest-utils \
    virtualbox-guest-x11

# Load modules
echo "vboxguest" >> /etc/modules
echo "vboxsf" >> /etc/modules
echo "vboxvideo" >> /etc/modules

echo "Virtualization drivers installed"
EOF

chmod +x chroot/root/install-drivers.sh
chroot chroot /bin/bash /root/install-drivers.sh

echo "Step 9: Cleaning up..."
rm -f chroot/root/*.sh
apt-get clean -y
rm -rf chroot/var/lib/apt/lists/*

echo "Step 10: Creating bootable ISO..."
# Create ISO directory structure
mkdir -p $XUINS_DIR/iso/{boot/grub,live}

# Copy kernel and initrd
cp chroot/boot/vmlinuz-* $XUINS_DIR/iso/live/vmlinuz
cp chroot/boot/initrd.img-* $XUINS_DIR/iso/live/initrd.img

# Create squashfs filesystem
mksquashfs chroot $XUINS_DIR/iso/live/filesystem.squashfs -comp xz

# Create GRUB configuration
cat > $XUINS_DIR/iso/boot/grub/grub.cfg << 'EOF'
set default=0
set timeout=10

menuentry "Xuins Linux Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}

menuentry "Xuins Linux Live (no graphics)" {
    linux /live/vmlinuz boot=live components quiet
    initrd /live/initrd.img
}

menuentry "Xuins Linux Install" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}
EOF

# Create ISO
cd $XUINS_DIR/iso
xorriso -as mkisofs \
    -iso-level 3 \
    -full-iso9660-filenames \
    -volid "XUINS_LIVE" \
    -eltorito-boot boot/grub/bios.img \
    -no-emul-boot \
    -boot-load-size 4 \
    -boot-info-table \
    --eltorito-catalog boot/grub/boot.cat \
    --grub2-boot-info \
    --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
    -output "../xuins-live.iso" \
    -graft-points \
    "boot/grub/bios.img=/usr/lib/grub/i386-pc/boot_hybrid.img" \
    /.

echo ""
echo "=== Xuins Quick Build Complete! ==="
echo ""
echo "Created: $XUINS_DIR/xuins-live.iso"
echo ""
echo "You can test the ISO with:"
echo "  qemu-system-x86_64 -cdrom $XUINS_DIR/xuins-live.iso -m 4096"
echo ""
echo "Or burn to USB with:"
echo "  sudo dd if=$XUINS_DIR/xuins-live.iso of=/dev/sdX bs=4M status=progress"
echo ""
echo "Features included:"
echo "  - Debian Bullseye base"
echo "  - KDE Plasma desktop"
echo "  - VMware Tools (open-vm-tools)"
echo "  - VirtualBox Guest Additions"
echo "  - Default user: xuins/linux"
echo ""
echo "Next steps for customization:"
echo "1. Edit configs in $XUINS_DIR/configs/"
echo "2. Add custom packages in $XUINS_DIR/custom-packages/"
echo "3. Modify overlay files in $XUINS_DIR/overlay/"
echo "4. Create installation script"
echo ""
echo "This is a functional starting point for Xuins Linux development!"