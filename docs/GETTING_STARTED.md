# Getting Started with Xuins Linux Development

## Quick Start Method (Recommended for Beginners)

The fastest way to start developing Xuins Linux is using the quick-start approach:

### 1. Run the Quick Start Script
```bash
cd /home/user/xuins
sudo ./scripts/quick-start.sh
```

This will:
- Install required build tools
- Create a minimal Debian base system
- Install KDE Plasma desktop
- Add VMware and VirtualBox drivers
- Create a bootable ISO image

### 2. Test the ISO
Test in QEMU:
```bash
qemu-system-x86_64 -cdrom /home/user/xuins/xuins-live.iso -m 4096
```

Or test in VirtualBox/VMware by creating a new VM and using the ISO.

### 3. Customize Your Distro
Edit configuration files in `/home/user/xuins/configs/`

## Full LFS Method (Advanced)

If you want to build everything from scratch:

### Phase 1: Environment Setup
```bash
sudo ./scripts/phase1-setup.sh
```

### Phase 2: Cross Toolchain
```bash
sudo -u xuinsbuild bash
source /home/user/xuins/build/env.sh
./scripts/phase2-toolchain.sh
```

## Project Structure

```
xuins/
├── README.md              # Project overview
├── docs/                  # Documentation
│   ├── ARCHITECTURE.md   # Technical specifications
│   ├── BUILD_PLAN.md     # Detailed build phases
│   └── GETTING_STARTED.md # This file
├── scripts/              # Build scripts
│   ├── quick-start.sh    # Quick Debian-based build
│   ├── phase1-setup.sh   # LFS environment setup
│   └── phase2-toolchain.sh # Cross-compilation toolchain
├── configs/              # System configurations
│   ├── hostname         # System hostname
│   ├── hosts            # Network hosts file
│   └── fstab            # Filesystem table
├── build/                # Build directory (created)
├── overlay/              # Files to overlay on base system
├── custom-packages/      # Custom .deb packages
└── iso/                  # ISO creation directory
```

## Development Workflow

### 1. Quick Iteration
Use the quick-start method for rapid prototyping:
```bash
# Make changes to configs/
# Run quick-start.sh
# Test in VM
# Repeat
```

### 2. Custom Package Creation
Place custom .deb packages in `custom-packages/` directory.

### 3. System Overlay
Add files to `overlay/` directory to be copied into the final system.

## Testing

### Virtualization Testing
- **VirtualBox**: Test Guest Additions functionality
- **VMware**: Test open-vm-tools integration
- **QEMU/KVM**: Test general virtualization

### Hardware Testing
When ready, test on physical hardware with:
- Intel/AMD CPUs
- Different graphics cards
- Various network adapters

## Next Steps

1. **Branding**: Create Xuins-themed wallpapers, icons, and login screen
2. **Package Selection**: Choose default applications beyond KDE
3. **Installation System**: Create graphical installer
4. **Repository Setup**: Build APT repository with custom packages
5. **Documentation**: Create user guide and installation manual

## Resources

- [Linux From Scratch](http://www.linuxfromscratch.org/)
- [Debian Live Build](https://live-team.pages.debian.net/live-manual/)
- [KDE Development](https://community.kde.org/Get_Involved/development)
- [APT Package Management](https://wiki.debian.org/Apt)

## Support

For issues with the build process, check logs in `/home/user/xuins/logs/`

Remember: Building a complete Linux distribution is a complex but rewarding process. Start with the quick-start method to get something working quickly, then gradually replace components with your own implementations.