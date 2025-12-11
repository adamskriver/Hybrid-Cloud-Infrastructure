# Monitoring Stack - Implementation Guide

## 📋 Overview

```
YOUR TARGETS
    ↓
Node/Windows/Nginx Exporters (collect metrics)
    ↓
Prometheus (scrapes every 15s, stores metrics)
    ↓
Grafana (queries Prometheus, visualizes)
    ↓
Infrastructure Monitoring Dashboard (6 panels)
```

## 🚀 Quick Deploy (3 Steps)

### Step 1: Boot bwmonitor VM
```
Proxmox → Clone ubuntu-docker-template
→ Start VM → VM is now at 192.168.2.15
```

### Step 2: Run Deployment Script
```bash
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.15
./deploy-monitoring.sh ~/BLACKWOOD
```

### Step 3: Access Services
- Prometheus: http://192.168.2.15:9090
- Grafana: http://192.168.2.15:3000 (admin/admin)

**Done!** ✅

## 📊 Dashboard Breakdown

Your all-in-one dashboard includes 6 key panels:

### Panel 1: Service Status Overview
**Shows**: Which targets are reachable
- Green = UP (receiving metrics)
- Red = DOWN (not responding)
- Instant health check

### Panel 2: CPU Usage by Instance
**Shows**: CPU % over time
- 5-minute average
- Mean and max values
- Color thresholds: Normal (green) → Warning (yellow at 50%) → Critical (red at 80%+)
- Useful for: Detecting CPU spikes, identifying bursty processes

### Panel 3: Memory Usage by Instance
**Shows**: Memory utilization % over time
- Available memory percentage
- Detects memory leaks
- Color thresholds: Normal (green) → Warning (yellow at 70%) → Critical (red at 90%+)
- Useful for: Preventing OOM conditions

### Panel 4: Disk Usage by Instance
**Shows**: Disk usage per device
- Per-filesystem tracking
- Early warning for full disks
- Color thresholds: Normal (green) → Warning (yellow at 70%) → Critical (red at 90%+)
- Useful for: Capacity planning, preventing disk-full outages

### Panel 5: Network I/O by Instance
**Shows**: Network throughput (bytes/sec)
- Separate TX (transmit) and RX (receive) lines
- Per-device breakdown
- Excludes loopback interface
- Useful for: Detecting network saturation, bandwidth usage

### Panel 6: System Load Average
**Shows**: 1m, 5m, 15m load averages
- Indicates how busy the system is
- Load = # of processes waiting for CPU
- Color thresholds: Normal (green) → Warning (yellow at 2.0) → Critical (red at 4.0+)
- Useful for: Identifying sustained load vs spikes

## 🎯 Customization Examples

### Example 1: Add a CPU Threshold Alert Panel

1. Click **Edit** on dashboard
2. Click **Add Panel**
3. In Query section, enter:
   ```
   100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
   ```
4. Change visualization to **Stat** (big number)
5. In Thresholds section:
   - Green: 0-79
   - Yellow: 80-89
   - Red: 90+
6. Click **Save**

Result: Big number showing if CPU is critical

### Example 2: Add a Disk Space Alert Panel

1. Click **Add Panel**
2. Enter query:
   ```
   (1 - (node_filesystem_avail_bytes{fstype!~"tmpfs"} / node_filesystem_size_bytes{fstype!~"tmpfs"})) * 100
   ```
3. Visualization: **Gauge**
4. Set max to 100
5. Set thresholds: 0-70 (green), 70-90 (yellow), 90+ (red)
6. Save

Result: Circular gauge per disk showing capacity

### Example 3: Track a Specific Service

Example: Monitor only your Nginx proxy

1. Add Panel
2. Query:
   ```
   up{job="nginx-proxy-sea1"}
   ```
3. Visualization: **Stat**
4. Click **Instant** (not time-series)
5. Add display name: "proxy-sea1 Status"
6. Save

Result: Green/red indicator for that service

## 📈 PromQL Query Categories

All these are in `PROMQL_EXAMPLES.md` - copy directly:

| Category | Example Query |
|----------|---------------|
| **Health** | `up` (shows all targets) |
| **CPU** | `100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)` |
| **Memory** | `(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100` |
| **Disk** | `(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100` |
| **Network** | `rate(node_network_receive_bytes_total[5m])` |
| **Load** | `node_load1` |

## 🔧 Configuration Files

### prometheus.yml (What to Monitor)
Edit to add/remove targets:
```yaml
scrape_configs:
  - job_name: 'my-new-service'
    static_configs:
      - targets: ['192.168.x.x:9100']
```

### alerts.yml (When to Alert)
Edit to change thresholds:
```yaml
- alert: HighCPUUsage
  expr: CPU > 80    # Change to 75, 85, etc.
  for: 5m           # Change to 1m, 10m, etc.
```

### infrastructure-monitoring.json (How to Display)
Edit via Grafana UI or directly as JSON

## 📋 Task Checklist

- [ ] Clone ubuntu-docker-template in Proxmox
- [ ] Boot bwmonitor VM
- [ ] SSH into bwmonitor
- [ ] Run: `./deploy-monitoring.sh ~/BLACKWOOD`
- [ ] Wait 30 seconds for startup
- [ ] Visit http://192.168.2.15:9090 → Status → Targets (verify all green)
- [ ] Visit http://192.168.2.15:3000 → Enter dashboard
- [ ] Change Grafana admin password
- [ ] Customize dashboard panels as needed
- [ ] Bookmark the dashboard URLs

## 🎨 Panel Customization

Each panel can be modified:

| Setting | Options |
|---------|---------|
| **Visualization** | Line graph, Bar graph, Gauge, Stat, Table, Pie chart |
| **Colors** | Green/Yellow/Red thresholds |
| **Axes** | Min/Max values, units (%, bytes, Bps, etc.) |
| **Legend** | Show/hide, position, calculations |
| **Refresh** | Auto-update rate |

## 🚨 Alert System

Your alerts auto-detect:

| Alert | Triggers When | Action |
|-------|---------------|--------|
| High CPU | CPU > 80% for 5+ min | Check what's using CPU |
| High Memory | Memory > 80% for 5+ min | Check for leaks |
| Low Disk | < 10% free for 5+ min | Clean up or expand |
| Service Down | Unreachable for 2+ min | Check connection/service |

## 📝 Common Tasks

### Add a New Target
1. Install exporter on target (node-exporter or wmi-exporter)
2. Edit `prometheus.yml` in `config/prometheus/`
3. Add job config with IP:port
4. Reload: `docker exec prometheus kill -HUP 1`
5. Check Prometheus Status → Targets

### Create Custom Dashboard
1. In Grafana, click **+** → **Dashboard**
2. Click **Add Panel**
3. Pick query from `PROMQL_EXAMPLES.md`
4. Configure visualization
5. Arrange panels
6. Save with descriptive name

### Export Dashboard
1. Open dashboard
2. Click settings (gear icon)
3. Click "JSON Model"
4. Copy all text
5. Save to file or share

### Change Alert Threshold
1. Edit `alerts.yml`
2. Change `expr: CPU > 80` to `CPU > 75` (or whatever)
3. Restart: `docker compose restart prometheus`
4. Done!

## 🔍 Troubleshooting

| Problem | Solution |
|---------|----------|
| Red targets in Prometheus | Exporter not running? Port wrong? Firewall blocking? |
| Empty dashboard | Wait 30s? Refresh? Check data source in Grafana settings |
| Docker won't start | Check logs: `docker compose logs` |
| High CPU from Prometheus | Reduce scrape_interval in config |
| Can't change password | Make sure you're logged in as admin |

## 📊 Performance

- **Storage**: ~1-2 GB per 30 days (6 targets)
- **Memory**: Prometheus ~300MB, Grafana ~200MB
- **CPU**: <5% on most systems
- **Network**: Minimal overhead

## 🔐 Security

Current setup is for **internal lab only**. For production:
- Change Grafana default password ⚠️
- Add reverse proxy with auth for Prometheus
- Enable HTTPS/TLS
- Restrict network access
- Backup regularly

## 📚 Help & Reference

| Need | File |
|------|------|
| Full setup details | `MONITORING_SETUP.md` |
| PromQL examples | `PROMQL_EXAMPLES.md` |
| Quick commands | `QUICK_REFERENCE.md` |
| VM setup | `ubuntu-docker-template.md` |
| Overview | `MONITORING_SUMMARY.md` |

## 🎯 Success Indicators

You'll know it's working when:

✅ All 6 targets show green in Prometheus Status → Targets  
✅ Dashboard loads without "No Data" messages  
✅ Graphs show CPU/Memory/Disk trends over time  
✅ Refreshes every 30 seconds with new data  
✅ Can view individual instance metrics by clicking panels  
✅ Can modify panel queries and see results instantly  

## 💡 Next Steps

1. **Get comfortable with dashboards** - click around, modify panels
2. **Learn PromQL** - use examples from `PROMQL_EXAMPLES.md`
3. **Add more targets** - as you add services (databases, APIs, etc.)
4. **Create role-specific dashboards** - one for ops, one for devs, etc.
5. **Set up alerting** - integrate with Slack when thresholds hit
6. **Advanced queries** - use rate(), increase(), topk() functions

---

**Status**: Ready to deploy ✅  
**Deployment Time**: ~5 minutes  
**Maintenance**: Minimal (check once daily)
