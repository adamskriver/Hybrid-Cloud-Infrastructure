#!/bin/bash
# Complete deployment script for Prometheus rebuild with Windows exporter config
# Run with: sudo ./deploy_prometheus.sh

set -e

echo "🚀 Prometheus Deployment Script"
echo "================================"
echo ""

# Step 1: Update config file
echo "📝 Step 1: Updating Prometheus configuration..."
if [ -f /tmp/prometheus.yml ]; then
    cp /tmp/prometheus.yml /etc/prometheus/prometheus.yml
    chown root:root /etc/prometheus/prometheus.yml
    chmod 644 /etc/prometheus/prometheus.yml
    echo "✓ Config file updated"
else
    echo "❌ Error: /tmp/prometheus.yml not found"
    exit 1
fi

echo ""
echo "🔧 Step 2: Rebuilding Docker container..."

# Stop and remove old container
if docker ps -a | grep -q prometheus; then
    echo "  🛑 Stopping old Prometheus container..."
    docker stop prometheus 2>/dev/null || true
    echo "  🗑️  Removing old container..."
    docker rm prometheus 2>/dev/null || true
fi

# Create new container
echo "  🚀 Creating new Prometheus container..."
docker run -d \
  --name prometheus \
  --restart unless-stopped \
  -p 9090:9090 \
  -v /etc/prometheus:/etc/prometheus \
  -v prometheus_data:/prometheus \
  prom/prometheus:latest \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/prometheus \
  --web.console.libraries=/usr/share/prometheus/console_libraries \
  --web.console.templates=/usr/share/prometheus/consoles

echo "✓ New container created"

# Wait for startup
echo ""
echo "⏳ Waiting for Prometheus to start..."
sleep 5

# Verification
echo ""
echo "✅ Deployment Complete!"
echo ""
echo "📊 Verification:"
echo "   Web UI: http://192.168.2.15:9090"
echo "   Targets: http://192.168.2.15:9090/targets"
echo ""
echo "📋 Expected Scrape Targets:"
echo "   ✓ prometheus"
echo "   ✓ node-bwmonitor"
echo "   ✓ node-proxmox"
echo "   ✓ windows-blackwood (NEW)"
echo "   ✓ windows-whitewood (NEW)"
echo "   ✓ nginx-proxy-sea1"
echo ""
echo "🎯 All targets should show 'UP' status (green checkmarks)"
echo ""
echo "✨ Done!"
