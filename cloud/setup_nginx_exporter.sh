#!/bin/bash
# Setup Nginx Prometheus Exporter on proxy-sea1 (Vultr Debian server)
# This script installs and configures nginx-prometheus-exporter to expose Nginx metrics

set -e  # Exit on any error

echo "=== Setting up Nginx Prometheus Exporter on proxy-sea1 ==="

# 1. Install nginx-prometheus-exporter
echo "--- Installing nginx-prometheus-exporter ---"
sudo apt update
sudo apt install -y prometheus-nginx-exporter

# 2. Configure Nginx stub_status endpoint
echo "--- Configuring Nginx stub_status endpoint ---"

# Create a separate config file for the stub_status endpoint
sudo tee /etc/nginx/sites-available/nginx-status > /dev/null <<'EOF'
# Nginx stub_status endpoint for prometheus exporter
server {
    listen 127.0.0.1:8080;
    server_name localhost;

    location /nginx_status {
        stub_status on;
        access_log off;
        allow 127.0.0.1;
        deny all;
    }
}
EOF

# Enable the config
sudo ln -sf /etc/nginx/sites-available/nginx-status /etc/nginx/sites-enabled/nginx-status

# Test nginx configuration
echo "--- Testing Nginx configuration ---"
sudo nginx -t

# Reload nginx
echo "--- Reloading Nginx ---"
sudo systemctl reload nginx

# 3. Configure the nginx-prometheus-exporter service
echo "--- Configuring nginx-prometheus-exporter service ---"

# Create systemd override directory if it doesn't exist
sudo mkdir -p /etc/systemd/system/prometheus-nginx-exporter.service.d

# Create override configuration
sudo tee /etc/systemd/system/prometheus-nginx-exporter.service.d/override.conf > /dev/null <<'EOF'
[Service]
ExecStart=
ExecStart=/usr/bin/prometheus-nginx-exporter \
  --nginx.scrape-uri=http://127.0.0.1:8080/nginx_status \
  --web.listen-address=:9113
EOF

# Reload systemd
sudo systemctl daemon-reload

# 4. Enable and start the exporter
echo "--- Starting nginx-prometheus-exporter ---"
sudo systemctl enable prometheus-nginx-exporter
sudo systemctl restart prometheus-nginx-exporter

# 5. Wait a moment for the service to start
sleep 2

# 6. Verify the exporter is running
echo "--- Verifying nginx-prometheus-exporter status ---"
sudo systemctl status prometheus-nginx-exporter --no-pager

# 7. Test the metrics endpoint
echo ""
echo "--- Testing metrics endpoint ---"
curl -s http://localhost:9113/metrics | head -20

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "Nginx Prometheus Exporter is now running on port 9113"
echo "Metrics endpoint: http://localhost:9113/metrics"
echo ""
echo "Next steps:"
echo "1. Update Prometheus configuration on 192.168.2.15 to scrape this endpoint"
echo "2. Add the following to prometheus.yml scrape_configs:"
echo ""
echo "  # Nginx exporter on proxy-sea1 (Vultr)"
echo "  - job_name: 'nginx-proxy-sea1'"
echo "    static_configs:"
echo "      - targets: ['45.76.241.232:9113']"
echo "        labels:"
echo "          instance: 'proxy-sea1'"
echo ""
echo "3. Restart Prometheus: sudo docker restart prometheus"
echo "4. Import Grafana dashboard (dashboard JSON will be provided separately)"
