# Monitoring Stack Summary

## What Was Created

A complete Docker-based monitoring solution with **Prometheus** and **Grafana** that can be deployed on your bwmonitor VM (192.168.2.15).

## Files Generated

### Core Monitoring Stack

1. **`docker-compose-monitoring.yaml`** - Docker Compose configuration
   - Prometheus service (port 9090)
   - Grafana service (port 3000)
   - Node Exporter service (port 9100)
   - Persistent volumes for data

2. **`config/prometheus/prometheus.yml`** - Prometheus configuration
   - Scrape interval: 15 seconds
   - Configured jobs for all your targets:
     - bwmonitor (node exporter)
     - Proxmox host
     - BLACKWOOD (Windows)
     - WHITEWOOD (Windows)
     - nginx proxy (Vultr)

3. **`config/prometheus/alerts.yml`** - Alert rules
   - High CPU usage (>80%)
   - High memory usage (>80%)
   - Low disk space (<10%)
   - Service down detection

4. **`config/grafana/provisioning/datasources/prometheus.yaml`** - Grafana data source config
   - Automatically connects Grafana to Prometheus

5. **`config/grafana/provisioning/dashboards/infrastructure-monitoring.json`** - Main dashboard
   - Service status overview
   - CPU usage per instance
   - Memory usage per instance
   - Disk usage by device
   - Network I/O rates
   - System load averages
   - **All panels are fully editable and customizable**

### Documentation

1. **`MONITORING_SETUP.md`** - Complete setup and configuration guide
   - Step-by-step deployment instructions
   - Configuration details for each component
   - Common PromQL queries
   - Troubleshooting section
   - Backup and restore procedures

2. **`PROMQL_EXAMPLES.md`** - PromQL query reference
   - 50+ ready-to-use queries organized by category
   - Service health checks
   - CPU, memory, disk, network metrics
   - Multi-instance aggregations
   - Alert threshold examples
   - Copy-paste ready for Grafana panels

3. **`deploy-monitoring.sh`** - Automated deployment script
   - One-command setup from your repo
   - Creates all necessary directories
   - Copies configuration files
   - Starts all services
   - Displays connection information

## Dashboard Features

The included "Infrastructure Monitoring" dashboard provides:

### 1. Service Status Overview
- Shows all monitored targets (green = up, red = down)
- Quick health check at a glance

### 2. CPU Usage by Instance
- Time-series graph of CPU % over time
- Color thresholds: green (normal) → yellow (50%) → red (80%+)
- Displays mean and max values

### 3. Memory Usage by Instance
- Tracks available memory percentage
- Color thresholds: green (normal) → yellow (70%) → red (90%+)
- Shows trends over time

### 4. Disk Usage by Instance
- Per-device disk utilization
- Identifies which devices are filling up
- Color-coded thresholds

### 5. Network I/O by Instance
- Transmit and receive bytes per interface
- Excludes loopback interface
- Shows network throughput trends

### 6. System Load Average
- 1-minute, 5-minute, 15-minute load averages
- Useful for identifying load spikes
- Color-coded warnings for high load

## How to Customize

### Modify Dashboard Panels

1. Log into Grafana: `http://192.168.2.15:3000`
2. Open the "Infrastructure Monitoring" dashboard
3. Click the **Edit** button (pencil icon)
4. Click on any panel to modify it:
   - **Change metric**: Edit the PromQL query in the Query section
   - **Adjust colors**: Modify thresholds in the Thresholds section
   - **Change visualization**: Select different chart types (gauge, stat, etc.)
   - **Add panels**: Click "Add Panel" and paste queries from `PROMQL_EXAMPLES.md`
5. Click **Save** when done

### Add New Metrics

Use the `PROMQL_EXAMPLES.md` file for ready-made queries:
- Copy any query
- Create a new panel in Grafana
- Paste the query
- Adjust the panel settings as needed

### Modify Alert Rules

Edit `config/prometheus/alerts.yml`:
- Change thresholds (e.g., CPU > 80%)
- Add new alert conditions
- Modify alert severities
- Restart Prometheus: `docker compose restart prometheus`

### Add New Targets

Edit `config/prometheus/prometheus.yml`:
```yaml
  - job_name: 'my-new-service'
    static_configs:
      - targets: ['192.168.x.x:9100']
        labels:
          instance: 'service-name'
          service: 'type'
```

Reload config without restart:
```bash
docker exec prometheus kill -HUP 1
```

## Data Collected

### Per Target (Node Exporter)
- CPU usage (all cores, per-core, user/system/idle)
- Memory (used, available, free, swap)
- Disk (capacity, usage, I/O rates, utilization)
- Network (bytes/packets sent/received, errors, dropped)
- Load average (1m, 5m, 15m)
- Processes (running, sleeping, zombie)
- System uptime
- Context switches
- File descriptor usage

### Per Service (From Exporters)
- Windows machines: Process info, services, network stats
- Nginx proxy: Request rates, response times, error rates
- Proxmox host: VM/container metrics (when node-exporter installed)

## Next Steps

### 1. Deploy to bwmonitor VM

```bash
# SSH into bwmonitor
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.15

# Run automated deployment script
./deploy-monitoring.sh /path/to/BLACKWOOD
```

Or manually follow `MONITORING_SETUP.md` Quick Start section.

### 2. Verify Targets

1. Visit `http://192.168.2.15:9090`
2. Go to **Status → Targets**
3. Check that all targets show green (up)
4. If targets show red, consult troubleshooting in `MONITORING_SETUP.md`

### 3. Customize Dashboards

1. Visit `http://192.168.2.15:3000` (admin/admin)
2. Open "Infrastructure Monitoring" dashboard
3. Click Edit and customize panels
4. Use queries from `PROMQL_EXAMPLES.md` to add new panels

### 4. Add Missing Targets

If you see red targets in Prometheus:
1. Verify the exporter is running on the target
2. Check firewall/network connectivity
3. Verify the IP address and port in `prometheus.yml`
4. See `MONITORING_SETUP.md` Troubleshooting section

### 5. Export or Import Dashboards

**To export a dashboard:**
1. Open the dashboard in Grafana
2. Click dashboard settings (gear icon)
3. Click "JSON Model"
4. Copy and save the JSON

**To import a dashboard:**
1. In Grafana, click **+** → **Import**
2. Paste JSON or upload file
3. Select Prometheus data source
4. Click Import

## Architecture

```
┌─────────────────────────────────────────┐
│          Monitoring Targets             │
├─────────────────────────────────────────┤
│  • bwmonitor (node-exporter:9100)       │
│  • proxmox (node-exporter:9100)         │
│  • BLACKWOOD (windows-exporter:9182)    │
│  • WHITEWOOD (windows-exporter:9182)    │
│  • proxy-sea1 (nginx-exporter:9113)     │
└────────────────────┬────────────────────┘
                     │ (scrapes every 15s)
                     ▼
        ┌────────────────────────────┐
        │      Prometheus            │
        │  (Time-Series Database)    │
        │    :9090                   │
        └────────┬───────────────────┘
                 │ (queries metrics)
                 ▼
        ┌────────────────────────────┐
        │       Grafana              │
        │    (Visualization)         │
        │     :3000                  │
        └────────────────────────────┘
                 │
                 ▼
        ┌────────────────────────────┐
        │   Infrastructure Monitoring│
        │       Dashboard            │
        └────────────────────────────┘
```

## Performance Considerations

- **Scrape interval**: 15 seconds (good balance of granularity vs overhead)
- **Retention**: 30 days of metrics data
- **Storage**: ~1-2 GB per 30 days for 6 targets
- **CPU**: Minimal impact on monitored systems
- **Memory**: Prometheus ~300MB, Grafana ~200MB

## Security Notes

**Current setup (for internal lab only):**
- Default Grafana credentials: `admin/admin`
- No authentication on Prometheus
- HTTP only (no TLS)
- No network restrictions

**For production environments:**
1. Change Grafana password immediately
2. Add reverse proxy with authentication for Prometheus
3. Enable HTTPS/TLS
4. Restrict network access by IP
5. Regular backups of Grafana and Prometheus data

## Support & Troubleshooting

See `MONITORING_SETUP.md` for:
- Common issues and solutions
- Service startup problems
- Target connectivity issues
- Dashboard empty data
- Configuration changes without restart

## Quick Links

- **Prometheus**: http://192.168.2.15:9090
- **Grafana**: http://192.168.2.15:3000
- **Node Exporter**: http://192.168.2.15:9100/metrics

---

**Created**: October 2025  
**Repo**: z:\Nineriver Technologies\Dev\BLACKWOOD  
**Monitoring VM**: 192.168.2.15 (bwmonitor)
