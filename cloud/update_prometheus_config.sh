#!/bin/bash
# Script to update Prometheus configuration on bwmonitor (192.168.2.15)
# Run with: sudo ./update_prometheus_config.sh

set -e

echo "📝 Updating Prometheus configuration..."

# Move the config from /tmp to /etc/prometheus
if [ -f /tmp/prometheus.yml ]; then
    echo "✓ Found prometheus.yml in /tmp"
    cp /tmp/prometheus.yml /etc/prometheus/prometheus.yml
    chown root:root /etc/prometheus/prometheus.yml
    chmod 644 /etc/prometheus/prometheus.yml
    echo "✓ Config file updated with correct permissions"
else
    echo "❌ Error: /tmp/prometheus.yml not found"
    echo "Please upload the config file to /tmp first"
    exit 1
fi

# Restart Prometheus container
echo "🔄 Restarting Prometheus..."
docker restart prometheus

# Wait a moment for Prometheus to start
sleep 3

# Check if Prometheus is running
if docker ps | grep -q prometheus; then
    echo "✅ Prometheus restarted successfully!"
    echo ""
    echo "📊 Verification:"
    echo "   Web UI: http://192.168.2.15:9090"
    echo "   Check targets: http://192.168.2.15:9090/targets"
    echo ""
    echo "Updated job names:"
    echo "   • gpu-blackwood  → 192.168.2.5:9182"
    echo "   • gpu-whitewood  → 192.168.2.50:9182"
    echo "   • nginx-proxy-sea1 → 45.76.241.232:9113"
else
    echo "❌ Warning: Prometheus container may not be running"
    docker ps -a | grep prometheus
    exit 1
fi

echo "✨ Done!"
