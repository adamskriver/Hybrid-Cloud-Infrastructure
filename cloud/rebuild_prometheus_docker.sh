#!/bin/bash
# Script to rebuild Prometheus Docker container on bwmonitor (192.168.2.15)
# This will remove and recreate the Prometheus container

set -e

echo "🔧 Prometheus Docker Container Rebuild"
echo "========================================"
echo ""

# Check if container exists
if docker ps -a | grep -q prometheus; then
    echo "📦 Found existing Prometheus container"
    
    # Stop the container
    echo "🛑 Stopping Prometheus container..."
    docker stop prometheus 2>/dev/null || true
    
    # Remove the container
    echo "🗑️  Removing Prometheus container..."
    docker rm prometheus 2>/dev/null || true
    
    echo "✓ Old container removed"
else
    echo "ℹ️  No existing Prometheus container found"
fi

echo ""
echo "🚀 Creating new Prometheus container..."

# Create new Prometheus container with volume mount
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

echo "✓ New Prometheus container created"
echo ""

# Wait for container to start
echo "⏳ Waiting for Prometheus to start..."
sleep 5

# Check if container is running
if docker ps | grep -q prometheus; then
    echo "✅ Prometheus container is running!"
    echo ""
    echo "📊 Container Details:"
    docker ps | grep prometheus
    echo ""
    echo "📝 Configuration:"
    echo "   Config File: /etc/prometheus/prometheus.yml"
    echo "   Data Volume: prometheus_data"
    echo "   Port: 9090"
    echo ""
    echo "🔗 Access Prometheus:"
    echo "   Web UI: http://192.168.2.15:9090"
    echo "   Targets: http://192.168.2.15:9090/targets"
    echo ""
    echo "📋 Scrape Targets:"
    echo "   • prometheus (localhost:9090)"
    echo "   • node-bwmonitor (192.168.2.15:9100)"
    echo "   • node-proxmox (192.168.2.45:9100)"
    echo "   • windows-blackwood (192.168.2.5:9182)"
    echo "   • windows-whitewood (192.168.2.50:9182)"
    echo "   • nginx-proxy-sea1 (45.76.241.232:9113)"
else
    echo "❌ Warning: Prometheus container may not be running"
    docker ps -a | grep prometheus || echo "No Prometheus container found"
    exit 1
fi

echo ""
echo "✨ Rebuild complete!"
