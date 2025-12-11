#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# --- Script Configuration ---
LETSENCRYPT_EMAIL="your-email@example.com"
AI_DOMAIN="ai.9river.online"
MAIN_AI_DOMAIN="9river.online"
EMBY_DOMAIN="emby.9river.online"

# --- Home Network IP Addresses (via WireGuard) ---
OPENWEBUI_WIREGUARD_IP="192.168.2.60" # NEW: IP for the home OpenWebUI VM
EMBY_WIREGUARD_IP="192.168.2.50"
WIREGUARD_PORT="51820"

# --- Introduction ---
echo "--- Starting Vultr PROXY Server Configuration Script ---"
read -p "Press [Enter] to continue..."

# --- 1. System Update and Prerequisite Installation ---
echo "--- Updating system and installing prerequisites... ---"
sudo apt update
sudo apt upgrade -y
sudo apt install -y curl gnupg ca-certificates software-properties-common nginx ufw wireguard certbot python3-certbot-nginx nano net-tools

# --- 2. Configure Nginx Sites (Placeholder for Certbot) ---
echo "--- Configuring Nginx placeholders for Certbot... ---"
sudo rm -f /etc/nginx/sites-enabled/default
sudo mkdir -p /var/www/html
sudo chown www-data:www-data /var/www/html

# Create Nginx config for Open WebUI
sudo tee /etc/nginx/sites-available/$AI_DOMAIN.conf > /dev/null <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name $AI_DOMAIN $MAIN_AI_DOMAIN;
    root /var/www/html;
}
EOF

# Create Nginx config for Emby
sudo tee /etc/nginx/sites-available/$EMBY_DOMAIN.conf > /dev/null <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name $EMBY_DOMAIN;
    root /var/www/html;
}
EOF

# Enable the new sites
sudo ln -s /etc/nginx/sites-available/$AI_DOMAIN.conf /etc/nginx/sites-enabled/
sudo ln -s /etc/nginx/sites-available/$EMBY_DOMAIN.conf /etc/nginx/sites-enabled/

# Test Nginx configuration and reload
sudo nginx -t
sudo systemctl reload nginx

# --- 3. Create Placeholder WireGuard Configuration ---
echo "--- Creating WireGuard placeholder configuration... ---"
sudo tee /etc/wireguard/wg0.conf > /dev/null <<EOF
[Interface
PrivateKey = <PASTE_YOUR_VULTR_SERVER_PRIVATE_KEY_HERE>
Address = <YOUR_VULTR_SERVER_WIREGUARD_IP_HERE>

[Peer]
PublicKey = <PASTE_YOUR_HOME_GATEWAY_PUBLIC_KEY_HERE>
AllowedIPs = 192.168.2.0/24
Endpoint = <YOUR_HOME_PUBLIC_IP>:$WIREGUARD_PORT
PersistentKeepalive = 25
EOF

# --- 4. Configure Local Firewall (UFW) ---
echo "--- Configuring local firewall (UFW)... ---"
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https
sudo ufw allow $WIREGUARD_PORT/udp
yes | sudo ufw enable

# --- 5. Run Certbot to Get SSL Certificates ---
echo "--- Requesting SSL certificates from Certbot... ---"
echo "IMPORTANT: Ensure your DNS records are pointing to this server's IP before proceeding."
read -p "Press [Enter] to run Certbot..."

# Run Certbot for both sites
sudo certbot --nginx --non-interactive --agree-tos --redirect -m "$LETSENCRYPT_EMAIL" -d "$AI_DOMAIN,$MAIN_AI_DOMAIN"
sudo certbot --nginx --non-interactive --agree-tos --redirect -m "$LETSENCRYPT_EMAIL" -d "$EMBY_DOMAIN"

# --- 6. Update Nginx Configs with Final Proxy Settings ---
echo "--- Updating Nginx configs with final proxy settings... ---"

# Update Open WebUI Nginx config to proxy to the home VM
sudo sed -i '/server_name/a \
\    location / { \
\        proxy_pass http://'"$OPENWEBUI_WIREGUARD_IP"':8080; \
\        proxy_set_header Upgrade \$http_upgrade; \
\        proxy_set_header Connection "upgrade"; \
\        proxy_set_header Host \$host; \
\    }' /etc/nginx/sites-available/$AI_DOMAIN.conf

# Update Emby Nginx config to proxy to the home server
sudo sed -i '/server_name/a \
\    location / { \
\        proxy_pass http://'"$EMBY_WIREGUARD_IP"':8096; \
\        proxy_set_header Host \$host; \
\        proxy_set_header X-Real-IP \$remote_addr; \
\        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for; \
\        proxy_set_header X-Forwarded-Proto \$scheme; \
\        proxy_http_version 1.1; \
\        proxy_set_header Upgrade \$http_upgrade; \
\        proxy_set_header Connection "upgrade"; \
\    }' /etc/nginx/sites-available/$EMBY_DOMAIN.conf

# --- 7. Final Nginx Reload ---
echo "--- Testing and reloading final Nginx configuration... ---"
sudo nginx -t
sudo systemctl reload nginx

echo "--- Vultr Proxy Configuration Complete! ---"
echo "Manual steps remaining:"
echo "1. Configure the Vultr cloud firewall."
echo "2. Edit /etc/wireguard/wg0.conf with your real keys and IPs."
echo "3. Start WireGuard: sudo systemctl start wg-quick@wg0"