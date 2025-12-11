# Quick Reference - Monitoring Stack

## Files Created

```
BLACKWOOD/
├── docker-compose-monitoring.yaml       ← Main orchestration
├── deploy-monitoring.sh                 ← Auto-deploy script
├── MONITORING_SETUP.md                  ← Full setup guide
├── MONITORING_SUMMARY.md                ← Overview (this summary)
├── PROMQL_EXAMPLES.md                   ← Query reference
├── setup_bwmonitor.sh                   ← VM setup script
├── infrastructure/Database/
│   ├── configure-new-vm.sh              ← VM configuration
│   └── ubuntu-docker-template.md        ← Template guide
└── cloud/
    ├── config/prometheus/
    │   ├── prometheus.yml               ← Target configuration
    │   └── alerts.yml                   ← Alert rules
    └── config/grafana/provisioning/
        ├── datasources/prometheus.yaml
        └── dashboards/
            ├── dashboards.yaml
            └── infrastructure-monitoring.json
```

## One-Line Quick Start

SSH into bwmonitor, then:

```bash
./deploy-monitoring.sh ~/BLACKWOOD
```

## What Each Component Does

| Component | Port | Purpose |
|-----------|------|---------|
| **Prometheus** | 9090 | Scrapes metrics, stores time-series data, evaluates alerts |
| **Grafana** | 3000 | Visualizes metrics, creates dashboards, manages alerts |
| **Node Exporter** | 9100 | Collects system metrics (CPU, memory, disk, network) |

## Default Access

| Service | URL | Login |
|---------|-----|-------|
| Prometheus | http://192.168.2.15:9090 | None required |
| Grafana | http://192.168.2.15:3000 | admin / admin |
| Node Exporter Metrics | http://192.168.2.15:9100/metrics | None required |

## Monitored Targets

| Target | IP | Exporter Type |
|--------|-------|---|
| bwmonitor | 192.168.2.15 | Node Exporter |
| proxmox | 192.168.2.45 | Node Exporter |
| BLACKWOOD | 192.168.2.5 | Windows Exporter |
| WHITEWOOD | 192.168.2.50 | Windows Exporter |
| proxy-sea1 (Vultr) | 45.76.241.232 | Nginx Exporter |

## Dashboard Panels

| Panel | Metric | Type | Refresh |
|-------|--------|------|---------|
| Service Status | `up` | Status | Real-time |
| CPU Usage | `node_cpu_seconds_total` | Time-series | 5m window |
| Memory Usage | `node_memory_MemAvailable_bytes` | Time-series | 5m window |
| Disk Usage | `node_filesystem_avail_bytes` | Time-series | 5m window |
| Network I/O | `node_network_*` | Time-series | 5m window |
| Load Average | `node_load*` | Time-series | Real-time |

## Alert Thresholds

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| HighCPUUsage | CPU > 80% | Warning | 5 minutes |
| HighMemoryUsage | Memory > 80% | Warning | 5 minutes |
| LowDiskSpace | Disk < 10% free | Critical | 5 minutes |
| ServiceDown | Target unreachable | Critical | 2 minutes |

## Common PromQL Queries

### Health Checks
```promql
up                           # All targets status
up{job="node-bwmonitor"}     # Specific job
count(up == 1) / count(up) * 100  # % up
```

### CPU
```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

### Memory
```promql
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

### Disk
```promql
(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100
```

### Network
```promql
rate(node_network_receive_bytes_total[5m])   # RX rate
rate(node_network_transmit_bytes_total[5m])  # TX rate
```

**See `PROMQL_EXAMPLES.md` for 50+ queries**

## Customization Workflow

### Add a New Metric to Dashboard
1. Open Grafana: http://192.168.2.15:3000
2. Open "Infrastructure Monitoring" dashboard
3. Click **Edit**
4. Click **Add Panel**
5. In Query section, pick from `PROMQL_EXAMPLES.md`
6. Click **Save**

### Add a New Target to Monitor
1. Edit `cloud/config/prometheus/prometheus.yml`
2. Add job config:
   ```yaml
   - job_name: 'my-service'
     static_configs:
       - targets: ['192.168.x.x:9100']
   ```
3. Reload: `docker exec prometheus kill -HUP 1`
4. Verify in Prometheus: Status → Targets

### Modify Alert Rules
1. Edit `cloud/config/prometheus/alerts.yml`
2. Change thresholds or add new rules
3. Restart: `docker compose restart prometheus`

### Change Grafana Admin Password
1. Open Grafana: http://192.168.2.15:3000
2. Click user icon (top-right)
3. Select "Change Password"
4. Enter new password

## Troubleshooting Quick Tips

| Issue | Check |
|-------|-------|
| Targets showing red in Prometheus | Is exporter running? (`curl http://target:port/metrics`) |
| Grafana dashboard empty | Refresh page? Wait 30s for metrics? Check data source? |
| Docker containers won't start | Check logs: `docker compose logs` |
| No metrics for a target | Verify IP/port in prometheus.yml correct? |
| High CPU/Memory from Prometheus | Reduce scrape_interval in prometheus.yml |

## File Locations on bwmonitor VM

```
~/monitoring/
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
├── prometheus_data/      (persistent storage)
└── grafana_data/         (persistent storage)
```

## Docker Commands

```bash
# View running services
docker compose ps

# View logs
docker compose logs prometheus
docker compose logs grafana

# Restart service
docker compose restart prometheus

# Stop all services
docker compose down

# Start all services
docker compose up -d

# Execute command in container
docker exec prometheus prometheus --version
```

## Useful Links

- **Documentation**: MONITORING_SETUP.md
- **Query Examples**: PROMQL_EXAMPLES.md
- **VM Setup**: ubuntu-docker-template.md
- **Prometheus Docs**: https://prometheus.io/docs/
- **Grafana Docs**: https://grafana.com/docs/
- **Node Exporter Metrics**: https://github.com/prometheus/node_exporter

## Performance Baseline

- **Scrape Interval**: 15 seconds
- **Evaluation Interval**: 15 seconds
- **Data Retention**: 30 days
- **Disk Usage**: ~1-2 GB per 30 days
- **Prometheus Memory**: ~300 MB
- **Grafana Memory**: ~200 MB

## Configuration Files Summary

### prometheus.yml
- **Purpose**: Define what to monitor
- **Edit for**: Adding targets, changing scrape interval
- **Reload**: `docker exec prometheus kill -HUP 1`

### alerts.yml
- **Purpose**: Define alert conditions
- **Edit for**: Changing thresholds, adding alert rules
- **Reload**: `docker compose restart prometheus`

### infrastructure-monitoring.json
- **Purpose**: Dashboard definition
- **Edit for**: Adding/modifying panels
- **Modify**: Via Grafana UI or by editing JSON

## Backup Strategy

```bash
# Backup Prometheus data
tar -czf prometheus-backup.tar.gz ~/monitoring/prometheus_data/

# Backup Grafana data
tar -czf grafana-backup.tar.gz ~/monitoring/grafana_data/

# Backup all configs
tar -czf monitoring-config.tar.gz ~/monitoring/config/
```

## Next Level

- **Alerting**: Configure Slack/email notifications
- **Recording Rules**: Pre-compute common metrics
- **Custom Exporters**: Monitor application-specific metrics
- **High Availability**: Set up multiple Prometheus instances
- **Long-term Storage**: Use Prometheus remote storage (InfluxDB, etc.)
- **Advanced Dashboards**: Import from Grafana Labs gallery

---

**Quick Help**: See MONITORING_SETUP.md for full documentation  
**Query Help**: See PROMQL_EXAMPLES.md for metric examples  
**Setup Help**: See deploy-monitoring.sh for automated setup
