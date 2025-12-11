# 🚀 Quick Deployment Guide - Windows to Linux VM

## Overview

This guide shows you how to deploy the monitoring stack from your Windows dev PC to the bwmonitor VM.

---

## 📋 Prerequisites

✅ bwmonitor VM is running at 192.168.2.15  
✅ SSH key at `C:\Users\paul\.ssh\id_rsa_cloud`  
✅ All monitoring files in `z:\Nineriver Technologies\Dev\BLACKWOOD`  

---

## 🎯 Deployment (2 Steps)

### Step 1: Copy Files to VM (From Windows)

Run the PowerShell script from your dev PC:

```powershell
cd "z:\Nineriver Technologies\Dev\BLACKWOOD"
.\copy-to-bwmonitor.ps1
```

**What this does:**
- Tests SSH connection
- Creates directory structure on VM
- Copies docker-compose file
- Copies Prometheus config (prometheus.yml, alerts.yml)
- Copies Grafana config (datasources, dashboards)
- Sets correct permissions

**Expected output:**
```
========================================
  Copying Monitoring Stack to bwmonitor
========================================

[1/5] Testing SSH connection...
✅ Connected to 192.168.2.15

[2/5] Creating remote directories...
✅ Directories created

[3/5] Copying main files...
  → docker-compose-monitoring.yaml
    ✅ Copied
  → deploy-monitoring.sh
    ✅ Copied

[4/5] Copying Prometheus configuration...
  → prometheus.yml
    ✅ Copied
  → alerts.yml
    ✅ Copied

[5/5] Copying Grafana configuration...
  → prometheus.yaml (datasource)
    ✅ Copied
  → dashboards.yaml
    ✅ Copied
  → infrastructure-monitoring.json
    ✅ Copied

[6/6] Setting permissions...
✅ Permissions set

========================================
  ✅ Copy Complete!
========================================
```

---

### Step 2: Deploy Monitoring Stack (On VM)

SSH into the VM and run the deployment script:

```powershell
# From Windows PowerShell
ssh -i C:\Users\paul\.ssh\id_rsa_cloud bernie@192.168.2.15
```

Then on the VM:

```bash
# Run deployment
./deploy-monitoring.sh

# Or specify custom path
./deploy-monitoring.sh ~/monitoring
```

**What this does:**
- Verifies all config files are present
- Organizes files into proper structure
- Starts Docker containers (Prometheus, Grafana, Node Exporter)
- Waits for services to initialize

**Expected output:**
```
==========================================
Prometheus & Grafana Stack Deployment
==========================================

Monitoring directory: /home/bernie/monitoring

[1/5] Checking configuration files...
✅ Configuration files found

[2/5] Organizing files...
✅ Moved docker-compose.yaml to monitoring directory

[3/5] Verifying files...
✅ All required files present

[4/5] Starting Docker services...
[+] Running 4/4
 ✔ Network monitoring_monitoring    Created
 ✔ Container prometheus             Started
 ✔ Container grafana                Started
 ✔ Container node_exporter          Started

[5/5] Waiting for services to start (30 seconds)...

==========================================
✅ Deployment Complete!
==========================================

Services are now running:
NAME              IMAGE                    STATUS
prometheus        prom/prometheus:latest   Up
grafana           grafana/grafana:latest   Up
node_exporter     prom/node-exporter       Up

Access the services:
  • Prometheus:  http://192.168.2.15:9090
  • Grafana:     http://192.168.2.15:3000
  • Node Export: http://192.168.2.15:9100
```

---

## 🎉 Verification

### 1. Check Prometheus Targets

Open your browser: **http://192.168.2.15:9090**

Navigate to: **Status → Targets**

✅ All targets should show **green** (UP)

Expected targets:
- prometheus (localhost:9090)
- node-bwmonitor (192.168.2.15:9100)
- node-proxmox (192.168.2.45:9100)
- windows-blackwood (192.168.2.5:9182)
- windows-whitewood (192.168.2.50:9182)
- nginx-proxy-sea1 (45.76.241.232:9113)

### 2. Access Grafana Dashboard

Open your browser: **http://192.168.2.15:3000**

**Login:**
- Username: `admin`
- Password: `admin`
- Change password when prompted

**View Dashboard:**
1. Click **Dashboards** (left menu)
2. Select **Infrastructure Monitoring**
3. Verify all 6 panels show data:
   - Service Status Overview
   - CPU Usage by Instance
   - Memory Usage by Instance
   - Disk Usage by Instance
   - Network I/O by Instance
   - System Load Average

---

## 🔧 Troubleshooting

### Copy Script Issues

**Problem:** Cannot connect to VM
```
❌ Cannot connect to 192.168.2.15
```

**Solutions:**
- Verify VM is running: `ping 192.168.2.15`
- Check SSH key path is correct
- Ensure SSH service running on VM

---

**Problem:** Permission denied
```
Permission denied (publickey)
```

**Solutions:**
- Verify SSH key path: `C:\Users\paul\.ssh\id_rsa_cloud`
- Check key has correct permissions
- Ensure public key is in VM's `~/.ssh/authorized_keys`

---

### Deployment Script Issues

**Problem:** Configuration files not found
```
❌ Configuration files not found in /home/bernie/monitoring
```

**Solutions:**
- Run `copy-to-bwmonitor.ps1` first from Windows
- Verify files copied: `ls -la ~/monitoring/config/`

---

**Problem:** Docker containers won't start
```
Error response from daemon: ...
```

**Solutions:**
- Check Docker is running: `docker ps`
- View logs: `docker compose logs`
- Verify ports not in use: `netstat -tlnp | grep -E '9090|3000|9100'`

---

**Problem:** Targets showing red in Prometheus

**Solutions:**
- Check exporter running on target: `curl http://target:port/metrics`
- Verify network connectivity: `ping target-ip`
- Check firewall rules

---

## 🔄 Update/Re-deploy

If you make changes to configuration files:

### Update Config Only

```powershell
# From Windows, run copy script again
.\copy-to-bwmonitor.ps1
```

```bash
# On VM, reload Prometheus
docker exec prometheus kill -HUP 1

# Or restart everything
docker compose -f ~/monitoring/docker-compose-monitoring.yaml restart
```

### Full Re-deploy

```bash
# Stop services
cd ~/monitoring
docker compose down

# Run deployment again
./deploy-monitoring.sh
```

---

## 📁 File Locations After Copy

On the VM at `/home/bernie/`:

```
~/
├── deploy-monitoring.sh              ← Deployment script
└── monitoring/
    ├── docker-compose-monitoring.yaml
    ├── config/
    │   ├── prometheus/
    │   │   ├── prometheus.yml
    │   │   └── alerts.yml
    │   └── grafana/
    │       └── provisioning/
    │           ├── datasources/
    │           │   └── prometheus.yaml
    │           └── dashboards/
    │               ├── dashboards.yaml
    │               └── infrastructure-monitoring.json
    ├── prometheus_data/              ← Created by Docker
    └── grafana_data/                 ← Created by Docker
```

---

## ⚡ Quick Commands

### From Windows (PowerShell)

```powershell
# Copy files to VM
.\copy-to-bwmonitor.ps1

# SSH into VM
ssh -i C:\Users\paul\.ssh\id_rsa_cloud bernie@192.168.2.15

# Copy single file
scp -i C:\Users\paul\.ssh\id_rsa_cloud "local-file" bernie@192.168.2.15:~/remote-path/
```

### On VM (Bash)

```bash
# Deploy monitoring
./deploy-monitoring.sh

# Check container status
docker compose -f ~/monitoring/docker-compose-monitoring.yaml ps

# View logs
docker compose -f ~/monitoring/docker-compose-monitoring.yaml logs

# Restart services
docker compose -f ~/monitoring/docker-compose-monitoring.yaml restart

# Stop services
docker compose -f ~/monitoring/docker-compose-monitoring.yaml down

# Reload Prometheus config
docker exec prometheus kill -HUP 1
```

---

## 🎯 Success Checklist

After deployment, verify:

- [ ] copy-to-bwmonitor.ps1 completed without errors
- [ ] deploy-monitoring.sh completed successfully
- [ ] `docker compose ps` shows 3 containers running
- [ ] Prometheus accessible at http://192.168.2.15:9090
- [ ] All targets showing green in Prometheus
- [ ] Grafana accessible at http://192.168.2.15:3000
- [ ] Infrastructure Monitoring dashboard visible
- [ ] Dashboard panels showing data (CPU, Memory, etc.)
- [ ] Changed Grafana admin password

---

## 📚 Next Steps

1. **Customize Dashboard** - See `IMPLEMENTATION_GUIDE.md`
2. **Add Queries** - Use examples from `PROMQL_EXAMPLES.md`
3. **Configure Alerts** - Edit `alerts.yml` and reload
4. **Add Targets** - Edit `prometheus.yml` and reload

---

## 🔗 Quick Links

- **Prometheus**: http://192.168.2.15:9090
- **Grafana**: http://192.168.2.15:3000
- **Full Documentation**: See `MONITORING_SETUP.md`
- **Query Examples**: See `PROMQL_EXAMPLES.md`

---

**Total Time**: ~5 minutes  
**Difficulty**: ⭐ Easy  
**Result**: Full monitoring stack deployed and operational
