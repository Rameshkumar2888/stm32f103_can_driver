#!/usr/bin/env bash
# Build script for STM32F103 CAN Driver
# Compatible with Linux, macOS, and Windows (Git Bash)
#
# Usage:
#   ./build.sh           - Build debug configuration
#   ./build.sh clean     - Clean build artifacts
#   ./build.sh all       - Build all targets
#
# Windows (Git Bash) Requirements:
#   - Git Bash: https://git-scm.com/downloads/win
#   - GNU Arm Embedded Toolchain (arm-none-eabi-gcc) in PATH
#     Download: https://developer.arm.com/downloads/-/gnu-rm
#
# If arm-none-eabi-gcc is installed but not in PATH on Windows, set:
#   export ARM_TOOLCHAIN_PATH="/c/Program Files (x86)/GNU Arm Embedded Toolchain/10 2021.10/bin"
#   export PATH="$ARM_TOOLCHAIN_PATH:$PATH"

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/Debug"
TARGET="${1:-all}"

# Detect OS and set up environment
detect_os() {
    case "$(uname -s)" in
        Linux*)   OS="Linux" ;;
        Darwin*)  OS="macOS" ;;
        MINGW*|MSYS*|CYGWIN*)  OS="Windows" ;;
        *)        OS="Unknown" ;;
    esac
    echo "Detected OS: $OS"
}

# Check for required tools
check_tools() {
    local missing=0

    if ! command -v arm-none-eabi-gcc &>/dev/null; then
        echo "ERROR: arm-none-eabi-gcc not found in PATH."
        if [ "$OS" = "Windows" ]; then
            echo "  Download from: https://developer.arm.com/downloads/-/gnu-rm"
            echo "  After installing, add the bin directory to your PATH in Git Bash:"
            echo "    export PATH=\"/c/path/to/gcc-arm-none-eabi/bin:\$PATH\""
        fi
        missing=1
    fi

    if ! command -v make &>/dev/null; then
        echo "ERROR: make not found in PATH."
        if [ "$OS" = "Windows" ]; then
            echo "  Install via Git Bash by adding MinGW make, or install make separately."
        fi
        missing=1
    fi

    if [ $missing -ne 0 ]; then
        exit 1
    fi
}

detect_os
check_tools

echo "Build target: $TARGET"
echo "Build directory: $BUILD_DIR"

cd "$BUILD_DIR"
make "$TARGET"

echo ""
echo "Build complete."
