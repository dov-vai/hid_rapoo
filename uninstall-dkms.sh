#!/bin/bash

set -e

MODULE_NAME="hid-rapoo-vt3"
MODULE_VERSION="1.0.0"
KMOD_NAME="hid_rapoo_vt3"

if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (use sudo)"
    exit 1
fi

echo "Uninstalling ${MODULE_NAME} ${MODULE_VERSION} from DKMS..."

# Anchored so this never matches the in-tree hid_rapoo module.
if lsmod | grep -q "^${KMOD_NAME} "; then
    echo "Unloading module..."
    rmmod "${KMOD_NAME}" || true
fi

echo "Removing from DKMS..."
dkms remove -m "${MODULE_NAME}" -v "${MODULE_VERSION}" --all || true

echo "Removing source files..."
rm -rf "/usr/src/${MODULE_NAME}-${MODULE_VERSION}"

echo ""
echo "Uninstallation complete!"
