#!/bin/bash

# Automated deployment script for Prometheus & Grafana monitoring stack
# Usage: ./deploy-monitoring.sh [config_path]

set -e

# Default to ~/monitoring if no path provided
if [ -z "$1" ]; then
    MONITORING_DIR="$HOME/monitoring"
else
    MONITORING_DIR="$1"
fi

echo "=========================================="
echo "Prometheus & Grafana Stack Deployment"
echo "=========================================="
echo ""
echo "Monitoring directory: $MONITORING_DIR"
echo ""

# Check if config files exist
echo "[1/5] Checking configuration files..."
if [ ! -f "$MONITORING_DIR/config/prometheus/prometheus.yml" ]; then
    echo "❌ Configuration files not found in $MONITORING_DIR"
    echo ""
    echo "Please run copy-to-bwmonitor.ps1 first from your dev machine"
    exit 1
fi
echo "✅ Configuration files found"

# Move docker-compose to monitoring directory if in home
echo "[2/5] Organizing files..."
if [ -f "$HOME/docker-compose-monitoring.yaml" ]; then
    mv "$HOME/docker-compose-monitoring.yaml" "$MONITORING_DIR/"
    echo "✅ Moved docker-compose.yaml to monitoring directory"
fi

# Verify all files present
echo "[3/5] Verifying files..."
REQUIRED_FILES=(
    "$MONITORING_DIR/docker-compose-monitoring.yaml"
    "$MONITORING_DIR/config/prometheus/prometheus.yml"
    "$MONITORING_DIR/config/prometheus/alerts.yml"
    "$MONITORING_DIR/config/grafana/provisioning/datasources/prometheus.yaml"
    "$MONITORING_DIR/config/grafana/provisioning/dashboards/dashboards.yaml"
    "$MONITORING_DIR/config/grafana/provisioning/dashboards/infrastructure-monitoring.json"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        echo "❌ Missing: $file"
        exit 1
    fi
done
echo "✅ All required files present"

# Start containers
echo "[4/5] Starting Docker services..."
cd "$MONITORING_DIR"
docker compose -f docker-compose-monitoring.yaml up -d

# Wait for services to start
echo "[5/5] Waiting for services to start (30 seconds)..."
sleep 30

# Display status
echo ""
echo "=========================================="
echo "✅ Deployment Complete!"
echo "=========================================="
echo ""
echo "Services are now running:"
echo ""
docker compose -f "$MONITORING_DIR/docker-compose-monitoring.yaml" ps
echo ""
echo "Access the services:"
echo "  • Prometheus:  http://$(hostname -I | awk '{print $1}'):9090"
echo "  • Grafana:     http://$(hostname -I | awk '{print $1}'):3000"
echo "  • Node Export: http://$(hostname -I | awk '{print $1}'):9100"
echo ""
echo "Grafana credentials: admin / admin"
echo ""
echo "Next steps:"
echo "  1. Change Grafana password on first login"
echo "  2. Verify targets in Prometheus Status → Targets"
echo "  3. View dashboards in Grafana"
echo ""
echo "Documentation: $REPO_PATH/MONITORING_SETUP.md"
echo ""
