#!/bin/bash

# Automated update script for proxy-sea1 (Vultr Ubuntu server)
# This script performs system updates and handles reboot requirements

set -e  # Exit on any error

echo "=== Starting system update for proxy-sea1 ==="
echo "Timestamp: $(date)"

# Update package list
echo "Running apt update..."
sudo apt update

# Upgrade packages
echo "Running apt upgrade..."
sudo apt upgrade -y

# Clean up
echo "Running apt autoremove..."
sudo apt autoremove -y

# Check if reboot is required
if [ -f /var/run/reboot-required ]; then
    echo "=== REBOOT REQUIRED ==="
    echo "A system reboot is required to complete the updates."
    echo "Reboot reason: $(cat /var/run/reboot-required.pkgs 2>/dev/null || echo 'System update')"

    # Optional: Automatically reboot (uncomment the next line if desired)
    # echo "Rebooting in 10 seconds... (Ctrl+C to cancel)"
    # sleep 10
    # sudo reboot

    echo "Please run 'sudo reboot' manually to complete the update."
    exit 1
else
    echo "=== Update completed successfully ==="
    echo "No reboot required."
fi

echo "=== System status after update ==="
echo "Kernel version: $(uname -r)"
echo "Uptime: $(uptime -p)"
echo "Available updates: $(apt list --upgradable 2>/dev/null | grep -c 'upgradable' || echo '0')"