#!/bin/bash

set -e

MODULE_NAME="hid-rapoo-vt3"
MODULE_VERSION="1.0.0"
KMOD_NAME="hid_rapoo_vt3"
DKMS_DIR="/usr/src/${MODULE_NAME}-${MODULE_VERSION}"

if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (use sudo)"
    exit 1
fi

if ! command -v dkms &> /dev/null; then
    echo "DKMS is not installed. Please install it first:"
    echo "  Fedora/RHEL: sudo dnf install dkms"
    echo "  Ubuntu/Debian: sudo apt install dkms"
    echo "  Arch: sudo pacman -S dkms"
    exit 1
fi

echo "Installing ${MODULE_NAME} ${MODULE_VERSION} with DKMS..."

echo "Copying source files to ${DKMS_DIR}..."
mkdir -p "${DKMS_DIR}"
cp -r "${KMOD_NAME}.c" Makefile dkms.conf "${DKMS_DIR}/"

echo "Adding module to DKMS..."
dkms add -m "${MODULE_NAME}" -v "${MODULE_VERSION}" || true

echo "Building module..."
dkms build -m "${MODULE_NAME}" -v "${MODULE_VERSION}"

echo "Installing module..."
dkms install -m "${MODULE_NAME}" -v "${MODULE_VERSION}"

# depmod silently drops a module whose name collides with an in-tree one,
# which makes a broken install look identical to a working one.
RESOLVED=$(modinfo -n "${KMOD_NAME}" 2>/dev/null || true)
case "${RESOLVED}" in
    */extra/*|*/updates/*)
        ;;
    "")
        echo "ERROR: ${KMOD_NAME} is not registered with depmod." >&2
        exit 1
        ;;
    *)
        echo "ERROR: ${KMOD_NAME} resolves to ${RESOLVED}, not the DKMS build." >&2
        echo "Another module is shadowing it - rename this one before continuing." >&2
        exit 1
        ;;
esac

echo "Loading module..."
modprobe "${KMOD_NAME}"

echo ""
echo "Installation complete!"
echo "The module will automatically load on boot and after kernel updates."
echo ""
echo "To check module status: lsmod | grep ${KMOD_NAME}"
echo "To view module info: modinfo ${KMOD_NAME}"
