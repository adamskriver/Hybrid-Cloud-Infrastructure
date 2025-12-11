#!/bin/bash

# Quick configuration script for VMs cloned from ubuntu-docker-template
# Usage: ./configure-new-vm.sh <hostname> <ip-address>

if [ $# -ne 2 ]; then
    echo "Usage: $0 <hostname> <ip-address>"
    echo "Example: $0 bw-postgresql 192.168.2.20"
    exit 1
fi

NEW_HOSTNAME=$1
NEW_IP=$2

echo "=== Configuring VM ==="
echo "Hostname: $NEW_HOSTNAME"
echo "IP Address: $NEW_IP"
echo ""

# Set hostname
echo "Setting hostname to $NEW_HOSTNAME..."
sudo hostnamectl set-hostname $NEW_HOSTNAME

# Configure static IP with modern netplan syntax
echo "Configuring static IP $NEW_IP..."
sudo tee /etc/netplan/00-installer-config.yaml > /dev/null << EOF
network:
  version: 2
  renderer: networkd
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - $NEW_IP/24
      routes:
        - to: default
          via: 192.168.2.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
EOF

# Apply netplan
echo "Applying network configuration..."
sudo netplan apply

# Regenerate machine ID
echo "Regenerating machine ID..."
sudo rm -f /etc/machine-id
sudo systemd-machine-id-setup

# Regenerate SSH host keys
echo "Regenerating SSH host keys..."
sudo rm -f /etc/ssh/ssh_host_*
sudo dpkg-reconfigure -f noninteractive openssh-server

echo ""
echo "=== Configuration Complete ==="
echo "New hostname: $NEW_HOSTNAME"
echo "New IP: $NEW_IP"
echo ""
echo "VM will reboot in 5 seconds..."
echo "After reboot, connect using: ssh -i ~/.ssh/id_rsa_cloud bernie@$NEW_IP"
sleep 5
sudo reboot
