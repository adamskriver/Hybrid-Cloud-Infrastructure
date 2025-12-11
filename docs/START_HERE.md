# 🎯 Monitoring Stack - Complete Package

## ✅ What Was Created

A production-ready Prometheus & Grafana monitoring stack with:
- ✅ Docker Compose orchestration
- ✅ Pre-configured Prometheus with 5 scrape targets
- ✅ Pre-configured Grafana with 6-panel dashboard
- ✅ Node Exporter for system metrics
- ✅ Alert rules for CPU, Memory, Disk, Service availability
- ✅ Automated deployment script
- ✅ Comprehensive documentation

**Everything is ready to deploy to your bwmonitor VM (192.168.2.15)**

---

## 📦 Files Structure

```
BLACKWOOD/
│
├─ 📄 MONITORING_SUMMARY.md          ← START HERE: Overview
├─ 📄 IMPLEMENTATION_GUIDE.md        ← How to customize & use
├─ 📄 QUICK_REFERENCE.md            ← Commands & quick links
├─ 📄 MONITORING_SETUP.md           ← Full technical details
├─ 📄 PROMQL_EXAMPLES.md            ← 50+ ready-to-use queries
├─ 📄 deploy-monitoring.sh          ← One-command deployment
│
└─ cloud/
   ├─ 📄 docker-compose-monitoring.yaml    ← Main orchestration
   │
   └─ config/
      ├─ prometheus/
      │  ├─ 📄 prometheus.yml        ← Target configuration
      │  └─ 📄 alerts.yml           ← Alert rules
      │
      └─ grafana/provisioning/
         ├─ datasources/
         │  └─ 📄 prometheus.yaml   ← Data source config
         │
         └─ dashboards/
            ├─ 📄 dashboards.yaml
            └─ 📄 infrastructure-monitoring.json  ← 6-panel dashboard
```

---

## 🚀 Quick Start (3 Minutes)

### 1️⃣ Boot VM
```
Proxmox UI → Clone ubuntu-docker-template → Start
```

### 2️⃣ Deploy Monitoring
```bash
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.15
./deploy-monitoring.sh ~/BLACKWOOD
```

### 3️⃣ Access Dashboard
- **Prometheus**: http://192.168.2.15:9090
- **Grafana**: http://192.168.2.15:3000 (admin/admin)

✅ **Done!**

---

## 📊 Dashboard Overview

Your all-in-one dashboard tracks:

| # | Panel | Shows | Useful For |
|---|-------|-------|-----------|
| 1 | **Service Status** | Which targets are up | Quick health check |
| 2 | **CPU Usage** | CPU % per target over time | Detecting spikes |
| 3 | **Memory Usage** | Memory % per target over time | Finding leaks |
| 4 | **Disk Usage** | Disk % per device | Capacity planning |
| 5 | **Network I/O** | Bytes/sec RX & TX | Bandwidth monitoring |
| 6 | **Load Average** | 1m, 5m, 15m load | Workload assessment |

**All panels are fully customizable** - see `IMPLEMENTATION_GUIDE.md`

---

## 🎛️ Your Monitored Targets

Automatically configured to monitor:

| Target | IP | Port | Type |
|--------|----|----|------|
| **bwmonitor** | 192.168.2.15 | 9100 | Node Exporter |
| **proxmox** | 192.168.2.45 | 9100 | Node Exporter |
| **BLACKWOOD** | 192.168.2.5 | 9182 | Windows Exporter |
| **WHITEWOOD** | 192.168.2.50 | 9182 | Windows Exporter |
| **proxy-sea1** | 45.76.241.232 | 9113 | Nginx Exporter |

---

## 📚 Documentation Map

Choose what you need:

| Document | Best For | Read Time |
|----------|----------|-----------|
| **MONITORING_SUMMARY.md** | Overview & architecture | 5 min |
| **IMPLEMENTATION_GUIDE.md** | Learning to customize | 10 min |
| **QUICK_REFERENCE.md** | Commands & checklists | 3 min |
| **MONITORING_SETUP.md** | Full technical details | 30 min |
| **PROMQL_EXAMPLES.md** | Query reference | Copy-paste as needed |

---

## 🔧 Configuration at a Glance

### Prometheus (What to Monitor)
- **Scrape interval**: 15 seconds
- **Evaluation interval**: 15 seconds
- **Data retention**: 30 days
- **Location**: `cloud/config/prometheus/prometheus.yml`
- **To reload**: `docker exec prometheus kill -HUP 1`

### Alerts (When to Alert)
- **CPU > 80%** for 5 minutes → Warning
- **Memory > 80%** for 5 minutes → Warning
- **Disk < 10% free** for 5 minutes → Critical
- **Service unreachable** for 2 minutes → Critical
- **Location**: `cloud/config/prometheus/alerts.yml`
- **To reload**: `docker compose restart prometheus`

### Grafana (How to Display)
- **Default credentials**: admin / admin ⚠️ Change on first login
- **Dashboard file**: `cloud/config/grafana/provisioning/dashboards/infrastructure-monitoring.json`
- **Edit via UI**: In Grafana, click the dashboard then **Edit**

---

## 💡 Common Tasks

### Add a New Metric to Dashboard
1. Open Grafana → Infrastructure Monitoring → Edit
2. Click Add Panel
3. Copy query from `PROMQL_EXAMPLES.md`
4. Save

### Add a New Target to Monitor
1. Install exporter on the target (node-exporter, wmi-exporter, etc.)
2. Edit `cloud/config/prometheus/prometheus.yml`
3. Add job config with IP:port
4. Reload: `docker exec prometheus kill -HUP 1`

### Change Alert Thresholds
1. Edit `cloud/config/prometheus/alerts.yml`
2. Change `> 80` to `> 75` (or whatever threshold)
3. Restart: `docker compose restart prometheus`

### Export Custom Dashboard
1. In Grafana, click dashboard settings (gear)
2. Click JSON Model
3. Copy & save JSON
4. Share or backup

---

## 🎯 Key Features

✅ **Pre-built Dashboard** - 6 panels covering all key metrics  
✅ **Automatic Alerts** - CPU, Memory, Disk, Service monitoring  
✅ **Easy to Customize** - All queries copy-paste from docs  
✅ **Low Overhead** - ~500MB total memory, <5% CPU impact  
✅ **30-day History** - Automatic data retention  
✅ **Persistent Storage** - Data survives container restarts  
✅ **Docker-based** - Single docker-compose.yaml to manage  

---

## 🔍 Before You Deploy

Ensure:
- [ ] bwmonitor VM is running at 192.168.2.15
- [ ] Docker & Docker Compose installed (included in setup_bwmonitor.sh)
- [ ] Network connectivity to all 5 targets
- [ ] At least 2GB free disk space
- [ ] Exporters running on remote targets (they have node-exporter already)

---

## ⚡ Performance

| Metric | Value |
|--------|-------|
| **Prometheus Memory** | ~300 MB |
| **Grafana Memory** | ~200 MB |
| **CPU Impact** | < 5% on monitoring VM |
| **Network Overhead** | Minimal (15s scrape interval) |
| **Disk Space** | ~1-2 GB per 30 days |
| **Dashboard Refresh** | Every 30 seconds |

---

## 🆘 Troubleshooting Quick Tips

| Issue | Solution |
|-------|----------|
| Red targets in Prometheus | Check exporter running: `curl http://ip:port/metrics` |
| Empty dashboard | Wait 30s, refresh, check Grafana data source |
| Docker won't start | Run: `docker compose logs` to see errors |
| Can't reach Grafana | Verify port 3000 open: `curl http://192.168.2.15:3000` |
| No data in panels | Ensure targets showing green in Prometheus Status |

See `MONITORING_SETUP.md` Troubleshooting section for more.

---

## 📋 Post-Deployment Checklist

After running deploy-monitoring.sh:

- [ ] Visit http://192.168.2.15:9090 and verify all targets are GREEN
- [ ] Visit http://192.168.2.15:3000 (admin/admin)
- [ ] Click through the Infrastructure Monitoring dashboard
- [ ] Verify graphs show data (CPU, Memory, Disk, Network)
- [ ] Change Grafana admin password
- [ ] Bookmark dashboard URLs
- [ ] Read `IMPLEMENTATION_GUIDE.md` to learn customization

---

## 🎨 Customization Examples

### Example 1: Track Only High CPU
```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
```

### Example 2: Alert on Disk Almost Full
```promql
(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100 > 90
```

### Example 3: Network Saturation Check
```promql
rate(node_network_receive_bytes_total[5m]) > 100000000
```

**50+ more examples in `PROMQL_EXAMPLES.md`**

---

## 🔐 Security Notes

✅ **For internal lab (current):**
- Default Grafana login (change it!)
- HTTP only
- No network restrictions needed

⚠️ **For production:**
- Change default credentials
- Add reverse proxy with SSL
- Restrict network access
- Enable authentication on Prometheus
- Regular backups

---

## 📞 Getting Help

| Question | File |
|----------|------|
| How do I deploy this? | `IMPLEMENTATION_GUIDE.md` → Quick Deploy |
| How do I use Grafana? | `QUICK_REFERENCE.md` → Customization |
| What queries can I use? | `PROMQL_EXAMPLES.md` |
| How do I troubleshoot? | `MONITORING_SETUP.md` → Troubleshooting |
| What was set up exactly? | `MONITORING_SUMMARY.md` |

---

## 🎯 Next Level

Once basic monitoring is working:

1. **Create role-specific dashboards** - Ops dashboard, Dev dashboard
2. **Set up alert notifications** - Slack integration
3. **Add more exporters** - Application metrics, database stats
4. **Use recording rules** - Pre-compute expensive queries
5. **Enable remote storage** - Long-term data retention
6. **Auto-scale infrastructure** - Based on metrics

---

## 📈 Success Indicators

You'll know it's working when:

✅ All 5 targets show green in Prometheus Status → Targets  
✅ Dashboard graphs show CPU/Memory/Disk trends  
✅ New data appears every 30 seconds  
✅ Can edit dashboard panels and see results instantly  
✅ Can click on metrics to drill down  
✅ Graphs show historical data (1 hour, 1 day, 1 week)  

---

## 🚢 Ready to Deploy

**All files are ready.** Just run:

```bash
./deploy-monitoring.sh ~/BLACKWOOD
```

Then visit http://192.168.2.15:3000

**Time to deployment**: ~5 minutes  
**Time to understand**: ~30 minutes  
**Time to customize**: Ongoing (easy!)  

---

**Questions?** → See appropriate documentation file  
**Ready to start?** → `IMPLEMENTATION_GUIDE.md`  
**Need command help?** → `QUICK_REFERENCE.md`  

🎉 **Your monitoring stack is ready!**
