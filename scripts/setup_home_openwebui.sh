#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

echo "--- Starting Home Lab Open WebUI VM Setup ---"
read -p "Press [Enter] to continue..."

# --- 1. System Update and Prerequisite Installation ---
echo "--- Updating system and installing prerequisites... ---"
sudo apt update
sudo apt upgrade -y
sudo apt install -y curl gnupg ca-certificates

# --- 2. Install Docker Engine (Ubuntu-Specific) ---
echo "--- Installing Docker... ---"
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# --- 3. Deploy Open WebUI Docker Container ---
echo "--- Starting Open WebUI Docker container... ---"
# Ensure the data directory exists
sudo mkdir -p /opt/open-webui/data
# Note: Using -p 8080:8080 to listen on all interfaces within the home LAN
sudo docker run -d -p 8080:8080 -v /opt/open-webui/data:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main

echo "--- Open WebUI Setup Complete! ---"
echo "The container is now running."
echo "Ensure this VM has a static IP of 192.168.2.60 on your LAN."