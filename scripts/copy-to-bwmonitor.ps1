# Copy Monitoring Stack Files to bwmonitor VM
# This script copies all monitoring configuration and deployment files to the VM

$SSH_KEY = "C:\Users\paul\.ssh\id_rsa_cloud"
$REMOTE_USER = "bernie"
$REMOTE_HOST = "192.168.2.15"
$REMOTE_PATH = "~/"
$LOCAL_PATH = "z:\Nineriver Technologies\Dev\BLACKWOOD"

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Copying Monitoring Stack to bwmonitor" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

# Test SSH connectivity
Write-Host "[1/5] Testing SSH connection..." -ForegroundColor Cyan
$testConnection = ssh -i $SSH_KEY "${REMOTE_USER}@${REMOTE_HOST}" "echo 'Connection successful'" 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Cannot connect to ${REMOTE_HOST}" -ForegroundColor Red
    Write-Host "Error: $testConnection" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Connected to ${REMOTE_HOST}" -ForegroundColor Green

# Create remote directories
Write-Host "`n[2/5] Creating remote directories..." -ForegroundColor Cyan
ssh -i $SSH_KEY "${REMOTE_USER}@${REMOTE_HOST}" @"
mkdir -p ~/monitoring/config/prometheus
mkdir -p ~/monitoring/config/grafana/provisioning/datasources
mkdir -p ~/monitoring/config/grafana/provisioning/dashboards
echo 'Directories created'
"@
Write-Host "✅ Directories created" -ForegroundColor Green

# Copy main files
Write-Host "`n[3/5] Copying main files..." -ForegroundColor Cyan
$mainFiles = @(
    "cloud\docker-compose-monitoring.yaml",
    "deploy-monitoring.sh"
)

foreach ($file in $mainFiles) {
    $fullPath = Join-Path $LOCAL_PATH $file
    if (Test-Path $fullPath) {
        Write-Host "  → $file" -ForegroundColor Gray
        scp -i $SSH_KEY "$fullPath" "${REMOTE_USER}@${REMOTE_HOST}:~/"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Copied" -ForegroundColor Green
        } else {
            Write-Host "    ❌ Failed" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠️  File not found: $file" -ForegroundColor Yellow
    }
}

# Copy Prometheus config files
Write-Host "`n[4/5] Copying Prometheus configuration..." -ForegroundColor Cyan
$prometheusFiles = @(
    "cloud\config\prometheus\prometheus.yml",
    "cloud\config\prometheus\alerts.yml"
)

foreach ($file in $prometheusFiles) {
    $fullPath = Join-Path $LOCAL_PATH $file
    if (Test-Path $fullPath) {
        Write-Host "  → $(Split-Path $file -Leaf)" -ForegroundColor Gray
        scp -i $SSH_KEY "$fullPath" "${REMOTE_USER}@${REMOTE_HOST}:~/monitoring/config/prometheus/"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Copied" -ForegroundColor Green
        } else {
            Write-Host "    ❌ Failed" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠️  File not found: $file" -ForegroundColor Yellow
    }
}

# Copy Grafana config files
Write-Host "`n[5/5] Copying Grafana configuration..." -ForegroundColor Cyan

# Datasource
$datasourcePath = Join-Path $LOCAL_PATH "cloud\config\grafana\provisioning\datasources\prometheus.yaml"
if (Test-Path $datasourcePath) {
    Write-Host "  → prometheus.yaml (datasource)" -ForegroundColor Gray
    scp -i $SSH_KEY "$datasourcePath" "${REMOTE_USER}@${REMOTE_HOST}:~/monitoring/config/grafana/provisioning/datasources/"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Copied" -ForegroundColor Green
    }
}

# Dashboard files
$dashboardFiles = @(
    "cloud\config\grafana\provisioning\dashboards\dashboards.yaml",
    "cloud\config\grafana\provisioning\dashboards\infrastructure-monitoring.json"
)

foreach ($file in $dashboardFiles) {
    $fullPath = Join-Path $LOCAL_PATH $file
    if (Test-Path $fullPath) {
        Write-Host "  → $(Split-Path $file -Leaf)" -ForegroundColor Gray
        scp -i $SSH_KEY "$fullPath" "${REMOTE_USER}@${REMOTE_HOST}:~/monitoring/config/grafana/provisioning/dashboards/"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Copied" -ForegroundColor Green
        } else {
            Write-Host "    ❌ Failed" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠️  File not found: $file" -ForegroundColor Yellow
    }
}

# Set permissions
Write-Host "`n[6/6] Setting permissions..." -ForegroundColor Cyan
ssh -i $SSH_KEY "${REMOTE_USER}@${REMOTE_HOST}" @"
chmod +x ~/deploy-monitoring.sh
chmod 644 ~/monitoring/config/prometheus/*.yml
chmod 644 ~/monitoring/config/grafana/provisioning/datasources/*.yaml
chmod 644 ~/monitoring/config/grafana/provisioning/dashboards/*.yaml
chmod 644 ~/monitoring/config/grafana/provisioning/dashboards/*.json
echo 'Permissions set'
"@
Write-Host "✅ Permissions set" -ForegroundColor Green

# Summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ✅ Copy Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Files copied to: ${REMOTE_HOST}" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. SSH into the VM:" -ForegroundColor White
Write-Host "     ssh -i $SSH_KEY ${REMOTE_USER}@${REMOTE_HOST}" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Run the deployment:" -ForegroundColor White
Write-Host "     ./deploy-monitoring.sh ~/monitoring" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. Access Grafana:" -ForegroundColor White
Write-Host "     http://192.168.2.15:3000 (admin/admin)" -ForegroundColor Gray
Write-Host ""
