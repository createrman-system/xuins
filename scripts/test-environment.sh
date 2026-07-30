#!/bin/bash

# Xuins Linux - Environment Test Script
# Tests if the build environment is properly set up

echo "=== Xuins Linux Environment Test ==="
echo "Testing build environment setup..."
echo ""

# Check essential commands
echo "1. Checking essential build tools:"
for cmd in gcc make g++ git curl wget tar gzip bzip2 xz; do
    if command -v $cmd &> /dev/null; then
        echo "  ✓ $cmd"
    else
        echo "  ✗ $cmd (missing)"
    fi
done

echo ""

# Check disk space
echo "2. Checking disk space in /home:"
df -h /home | tail -1
AVAILABLE=$(df /home --output=avail | tail -1)
if [ $AVAILABLE -lt 50000000 ]; then
    echo "  ⚠  Warning: Less than 50GB available (recommend 100GB+)"
else
    echo "  ✓ Sufficient disk space available"
fi

echo ""

# Check virtualization support
echo "3. Checking virtualization capabilities:"
if [ -f /proc/cpuinfo ]; then
    if grep -q -E 'vmx|svm' /proc/cpuinfo; then
        echo "  ✓ Hardware virtualization supported (KVM)"
    else
        echo "  ⚠  Hardware virtualization not detected (slower emulation)"
    fi
fi

echo ""

# Check sudo access
echo "4. Checking user permissions:"
if [ "$EUID" -eq 0 ]; then
    echo "  ✓ Running as root"
else
    echo "  ⚠  Not running as root (some scripts require sudo)"
fi

echo ""

# Check Xuins directory structure
echo "5. Checking Xuins project structure:"
XUINS_DIR="/home/user/xuins"
if [ -d "$XUINS_DIR" ]; then
    echo "  ✓ Xuins directory exists: $XUINS_DIR"
    
    # Check subdirectories
    for dir in scripts docs configs; do
        if [ -d "$XUINS_DIR/$dir" ]; then
            echo "    ✓ $dir/"
        else
            echo "    ✗ $dir/ (missing)"
        fi
    done
else
    echo "  ✗ Xuins directory not found"
fi

echo ""

# Check script permissions
echo "6. Checking script permissions:"
if [ -f "$XUINS_DIR/scripts/quick-start.sh" ]; then
    if [ -x "$XUINS_DIR/scripts/quick-start.sh" ]; then
        echo "  ✓ quick-start.sh is executable"
    else
        echo "  ✗ quick-start.sh is not executable (run: chmod +x scripts/quick-start.sh)"
    fi
fi

echo ""

# Summary
echo "=== Environment Test Summary ==="
echo "To start building Xuins Linux:"
echo ""
echo "Option A - Quick Start (recommended):"
echo "  sudo ./scripts/quick-start.sh"
echo ""
echo "Option B - Full LFS Build (advanced):"
echo "  1. sudo ./scripts/phase1-setup.sh"
echo "  2. sudo -u xuinsbuild bash"
echo "  3. source /home/user/xuins/build/env.sh"
echo "  4. ./scripts/phase2-toolchain.sh"
echo ""
echo "For more details, see docs/GETTING_STARTED.md"