#!/bin/bash

# Setup script for bwmonitor VM
# This script configures the VM for monitoring and database services

echo "=== Setting up bwmonitor VM ==="

# Configure passwordless sudo first
echo "Configuring passwordless sudo for bernie user..."
echo "bernie ALL=(ALL) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/bernie > /dev/null
sudo chmod 440 /etc/sudoers.d/bernie

# Update system packages
echo "Updating system packages..."
sudo apt-get update
sudo apt-get upgrade -y

# Install Docker
echo "Installing Docker..."
sudo apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Enable Docker service
echo "Enabling Docker service..."
sudo systemctl enable docker
sudo systemctl start docker

# Add current user to docker group
echo "Adding user to docker group..."
sudo usermod -aG docker $USER

# Install PostgreSQL client tools
echo "Installing PostgreSQL client..."
sudo apt-get install -y postgresql-client

# Configure static IP using netplan
echo "Configuring static IP (192.168.2.15)..."
sudo tee /etc/netplan/00-installer-config.yaml > /dev/null << 'NETPLAN'
network:
  version: 2
  renderer: networkd
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 192.168.2.15/24
      gateway4: 192.168.2.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
NETPLAN

# Apply netplan configuration
echo "Applying netplan configuration..."
sudo netplan apply

echo ""
echo "=== Setup Complete ==="
echo "The VM will now be at IP: 192.168.2.15"
echo "Please reconnect using: ssh bernie@192.168.2.15"
echo ""
echo "Note: You may need to log out and back in for docker group permissions to take effect"
