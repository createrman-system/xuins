#!/bin/bash

# Xuins Linux - Phase 2: Cross-Toolchain Build
# Builds the cross-compilation toolchain for LFS

set -e

echo "=== Xuins Linux - Phase 2: Cross-Toolchain Build ==="
echo "This script builds the cross-compilation toolchain for Xuins LFS."
echo "Must be run as xuinsbuild user after Phase 1 setup."
echo ""

# Check user
if [ "$(whoami)" != "xuinsbuild" ]; then
    echo "ERROR: This script must be run as xuinsbuild user"
    echo "Run: sudo -u xuinsbuild bash"
    exit 1
fi

# Load environment
source /home/user/xuins/build/env.sh

echo "Build environment loaded:"
echo "  Target: $XUINS_TARGET"
echo "  Sources: $XUINS_SOURCES"
echo "  Tools: $XUINS_TOOLS"
echo ""

# Create toolchain directories
echo "Creating toolchain directories..."
mkdir -p $XUINS_TOOLS/{bin,lib,include,share}
mkdir -p $XUINS_LOGS/phase2

# Extract downloaded sources
echo "Extracting LFS source packages..."
cd $XUINS_SOURCES/downloads

# Function to extract package
extract_package() {
    local pkg=$1
    echo "Extracting $pkg..."
    
    case $pkg in
        *.tar.gz) tar -xzf $pkg -C $XUINS_SOURCES 2>&1 | tee -a $XUINS_LOGS/phase2/extract.log ;;
        *.tar.xz) tar -xJf $pkg -C $XUINS_SOURCES 2>&1 | tee -a $XUINS_LOGS/phase2/extract.log ;;
        *.tar.bz2) tar -xjf $pkg -C $XUINS_SOURCES 2>&1 | tee -a $XUINS_LOGS/phase2/extract.log ;;
        *) echo "Unknown format: $pkg" ; return 1 ;;
    esac
    
    if [ $? -eq 0 ]; then
        echo "  ✓ $pkg"
    else
        echo "  ✗ Failed to extract $pkg"
        exit 1
    fi
}

# Extract core packages
for pkg in linux-*.tar.xz glibc-*.tar.xz gcc-*.tar.xz binutils-*.tar.xz; do
    if [ -f "$pkg" ]; then
        extract_package "$pkg"
    fi
done

echo "Source extraction complete."

# Build Binutils (Pass 1)
echo ""
echo "=== Building Binutils (Pass 1) ==="
cd $XUINS_SOURCES
BINUTILS_DIR=$(find . -maxdepth 1 -type d -name "binutils-*" | head -1)

if [ -z "$BINUTILS_DIR" ]; then
    echo "ERROR: Binutils source directory not found"
    exit 1
fi

echo "Building $BINUTILS_DIR..."
mkdir -p build-binutils
cd build-binutils

echo "Configuring Binutils..."
../$BINUTILS_DIR/configure \
    --prefix=$XUINS_TOOLS \
    --target=$XUINS_TARGET \
    --with-sysroot=$XUINS_TOOLS/$XUINS_TARGET \
    --disable-nls \
    --disable-werror 2>&1 | tee $XUINS_LOGS/phase2/binutils-configure.log

echo "Compiling Binutils..."
make $MAKEFLAGS 2>&1 | tee $XUINS_LOGS/phase2/binutils-make.log

echo "Installing Binutils..."
make install 2>&1 | tee $XUINS_LOGS/phase2/binutils-install.log

echo "✓ Binutils built and installed"

# Build GCC (Pass 1)
echo ""
echo "=== Building GCC (Pass 1) ==="
cd $XUINS_SOURCES
GCC_DIR=$(find . -maxdepth 1 -type d -name "gcc-*" | head -1)

if [ -z "$GCC_DIR" ]; then
    echo "ERROR: GCC source directory not found"
    exit 1
fi

echo "Building $GCC_DIR..."
mkdir -p build-gcc
cd build-gcc

# Download GCC prerequisites
echo "Downloading GCC prerequisites..."
cd ../$GCC_DIR
./contrib/download_prerequisites 2>&1 | tee $XUINS_LOGS/phase2/gcc-prerequisites.log

cd ../build-gcc

echo "Configuring GCC..."
../$GCC_DIR/configure \
    --prefix=$XUINS_TOOLS \
    --target=$XUINS_TARGET \
    --disable-nls \
    --disable-libsanitizer \
    --disable-libatomic \
    --disable-libgomp \
    --disable-libquadmath \
    --disable-libssp \
    --disable-libvtv \
    --disable-libstdcxx \
    --enable-languages=c,c++ 2>&1 | tee $XUINS_LOGS/phase2/gcc-configure.log

echo "Compiling GCC..."
make $MAKEFLAGS all-gcc 2>&1 | tee $XUINS_LOGS/phase2/gcc-make.log

echo "Installing GCC..."
make install-gcc 2>&1 | tee $XUINS_LOGS/phase2/gcc-install.log

echo "✓ GCC built and installed"

# Build Linux API Headers
echo ""
echo "=== Building Linux API Headers ==="
cd $XUINS_SOURCES
LINUX_DIR=$(find . -maxdepth 1 -type d -name "linux-*" | head -1)

if [ -z "$LINUX_DIR" ]; then
    echo "ERROR: Linux kernel source directory not found"
    exit 1
fi

echo "Installing Linux headers from $LINUX_DIR..."
cd $LINUX_DIR

make mrproper 2>&1 | tee $XUINS_LOGS/phase2/linux-mrproper.log

make headers 2>&1 | tee $XUINS_LOGS/phase2/linux-headers.log

find usr/include -name '.*' -delete
rm usr/include/Makefile
cp -r usr/include $XUINS_TOOLS/$XUINS_TARGET/ 2>&1 | tee $XUINS_LOGS/phase2/linux-cp.log

echo "✓ Linux headers installed"

# Build Glibc Headers
echo ""
echo "=== Building Glibc Headers ==="
cd $XUINS_SOURCES
GLIBC_DIR=$(find . -maxdepth 1 -type d -name "glibc-*" | head -1)

if [ -z "$GLIBC_DIR" ]; then
    echo "ERROR: Glibc source directory not found"
    exit 1
fi

echo "Building Glibc headers from $GLIBC_DIR..."
mkdir -p build-glibc
cd build-glibc

echo "Configuring Glibc..."
../$GLIBC_DIR/configure \
    --prefix=$XUINS_TOOLS/$XUINS_TARGET \
    --build=$(../$GLIBC_DIR/scripts/config.guess) \
    --host=$XUINS_TARGET \
    --target=$XUINS_TARGET \
    --with-headers=$XUINS_TOOLS/$XUINS_TARGET/include \
    --disable-werror \
    --enable-kernel=4.19 2>&1 | tee $XUINS_LOGS/phase2/glibc-configure.log

echo "Installing Glibc headers..."
make install-bootstrap-headers=yes install-headers 2>&1 | tee $XUINS_LOGS/phase2/glibc-headers.log

# Install csu object files
make csu/subdir_lib 2>&1 | tee $XUINS_LOGS/phase2/glibc-csu.log
install csu/crt1.o csu/crti.o csu/crtn.o $XUINS_TOOLS/$XUINS_TARGET/lib 2>&1 | tee $XUINS_LOGS/phase2/glibc-crt-install.log

# Create dummy libc.so
$XUINS_TARGET-gcc -nostdlib -nostartfiles -shared -x c /dev/null -o $XUINS_TOOLS/$XUINS_TARGET/lib/libc.so 2>&1 | tee $XUINS_LOGS/phase2/glibc-libcso.log

echo "✓ Glibc headers installed"

# Build Libstdc++ (Pass 1)
echo ""
echo "=== Building Libstdc++ (Pass 1) ==="
cd $XUINS_SOURCES/build-gcc

echo "Compiling Libstdc++..."
make $MAKEFLAGS all-target-libstdc++-v3 2>&1 | tee $XUINS_LOGS/phase2/libstdc++-make.log

echo "Installing Libstdc++..."
make install-target-libstdc++-v3 2>&1 | tee $XUINS_LOGS/phase2/libstdc++-install.log

echo "✓ Libstdc++ built and installed"

# Update PATH
export PATH="$XUINS_TOOLS/bin:$PATH"

# Verify toolchain
echo ""
echo "=== Verifying Cross-Toolchain ==="
echo "Checking $XUINS_TARGET-gcc..."
$XUINS_TARGET-gcc --version 2>&1 | head -1 | tee $XUINS_LOGS/phase2/toolchain-verify.log

echo "Checking $XUINS_TARGET-ld..."
$XUINS_TARGET-ld --version 2>&1 | head -1 | tee -a $XUINS_LOGS/phase2/toolchain-verify.log

# Create simple test program
echo ""
echo "=== Creating Test Program ==="
cat > test_hello.c << 'EOF'
#include <stdio.h>

int main() {
    printf("Hello from Xuins cross-toolchain!\n");
    return 0;
}
EOF

echo "Cross-compiling test program..."
$XUINS_TARGET-gcc test_hello.c -o test_hello.xuins 2>&1 | tee $XUINS_LOGS/phase2/test-compile.log

if [ -f "test_hello.xuins" ]; then
    echo "✓ Test program compiled successfully"
    file test_hello.xuins
else
    echo "✗ Test program compilation failed"
    exit 1
fi

# Create environment script for next phase
cat > $XUINS_BUILD/env-phase2.sh << 'EOF'
#!/bin/bash
# Xuins Phase 2 Environment

source /home/user/xuins/build/env.sh

export PATH="$XUINS_TOOLS/bin:$PATH"
export CC="$XUINS_TARGET-gcc"
export CXX="$XUINS_TARGET-g++"
export AR="$XUINS_TARGET-ar"
export AS="$XUINS_TARGET-as"
export LD="$XUINS_TARGET-ld"
export RANLIB="$XUINS_TARGET-ranlib"
export READELF="$XUINS_TARGET-readelf"
export STRIP="$XUINS_TARGET-strip"

echo "Xuins Phase 2 environment loaded"
echo "Cross-compiler: $CC"
EOF

chmod +x $XUINS_BUILD/env-phase2.sh

echo ""
echo "=== Phase 2 Complete! ==="
echo ""
echo "Cross-toolchain successfully built and installed in:"
echo "  $XUINS_TOOLS"
echo ""
echo "Next steps:"
echo "1. Source Phase 2 environment: source $XUINS_BUILD/env-phase2.sh"
echo "2. Begin Phase 3: Building basic system libraries"
echo "3. Continue with LFS Chapter 5 packages"
echo ""
echo "Toolchain verification:"
echo "  Cross-compiler: $XUINS_TARGET-gcc"
echo "  Target: $XUINS_TARGET"
echo "  Sysroot: $XUINS_TOOLS/$XUINS_TARGET"
echo ""
echo "All logs saved to: $XUINS_LOGS/phase2/"