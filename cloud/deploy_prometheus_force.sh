#!/bin/bash
# Force remove and rebuild Prometheus container
# This uses docker kill as an alternative when stop doesn't work

set -e

echo "🚀 Prometheus Force Rebuild Script"
echo "==================================="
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
echo "🔧 Step 2: Removing Docker container..."

# Use docker kill (force stop) instead of docker stop
if docker ps -a | grep -q "prometheus"; then
    echo "  ⚡ Force killing Prometheus container..."
    docker kill prometheus 2>/dev/null || true
    
    echo "  🗑️  Removing container..."
    docker rm prometheus 2>/dev/null || true
    
    echo "✓ Old container removed"
else
    echo "ℹ️  No existing Prometheus container found"
fi

# Wait a moment
sleep 2

echo ""
echo "🚀 Step 3: Creating new Prometheus container..."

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
if docker ps | grep -q prometheus; then
    echo ""
    echo "✅ Deployment Complete!"
    echo ""
    echo "📊 Container Info:"
    docker ps | grep prometheus
    echo ""
    echo "🔗 Access Prometheus:"
    echo "   Web UI: http://192.168.2.15:9090"
    echo "   Targets: http://192.168.2.15:9090/targets"
    echo ""
    echo "📋 Expected Scrape Targets:"
    echo "   ✓ prometheus"
    echo "   ✓ node-bwmonitor"
    echo "   ✓ node-proxmox"
    echo "   ✓ windows-blackwood"
    echo "   ✓ windows-whitewood"
    echo "   ✓ nginx-proxy-sea1"
    echo ""
    echo "✨ Done!"
else
    echo "❌ Error: Prometheus container failed to start"
    docker ps -a | grep prometheus || echo "No Prometheus container found"
    exit 1
fi
