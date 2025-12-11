# Prometheus & Grafana Monitoring Stack Setup

## Overview

This is a complete monitoring stack using Docker Compose with:
- **Prometheus** - Time-series database and alerting engine
- **Grafana** - Visualization and dashboarding
- **Node Exporter** - System metrics collection on the monitoring VM itself

## Directory Structure

```
cloud/
├── docker-compose-monitoring.yaml
├── config/
│   ├── prometheus/
│   │   ├── prometheus.yml          # Main Prometheus configuration
│   │   └── alerts.yml              # Alert rules
│   └── grafana/
│       └── provisioning/
│           ├── datasources/
│           │   └── prometheus.yaml # Prometheus data source
│           └── dashboards/
│               ├── dashboards.yaml # Dashboard provisioning config
│               └── infrastructure-monitoring.json  # Dashboard JSON
```

## Quick Start

### 1. Prepare the bwmonitor VM

First, ensure you've converted the VM to a template and created a fresh instance at 192.168.2.15.

Boot the VM and configure it:

```powershell
# From your dev PC
ssh -i C:\Users\paul\.ssh\id_rsa_cloud bernie@192.168.2.15
```

### 2. Copy files to the VM

```powershell
# Copy docker-compose and config files
scp -i C:\Users\paul\.ssh\id_rsa_cloud -r `
  "z:\Nineriver Technologies\Dev\BLACKWOOD\cloud\docker-compose-monitoring.yaml" `
  bernie@192.168.2.15:~/

scp -i C:\Users\paul\.ssh\id_rsa_cloud -r `
  "z:\Nineriver Technologies\Dev\BLACKWOOD\cloud\config" `
  bernie@192.168.2.15:~/
```

### 3. Set up directory structure and permissions

```bash
# SSH into the VM
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.15

# Create necessary directories
mkdir -p ~/monitoring/config/prometheus
mkdir -p ~/monitoring/config/grafana/provisioning/datasources
mkdir -p ~/monitoring/config/grafana/provisioning/dashboards

# Move files
mv ~/docker-compose-monitoring.yaml ~/monitoring/
mv ~/config/prometheus/* ~/monitoring/config/prometheus/
mv ~/config/grafana/* ~/monitoring/config/grafana/

cd ~/monitoring
```

### 4. Start the monitoring stack

```bash
docker compose -f docker-compose-monitoring.yaml up -d

# Verify services are running
docker compose -f docker-compose-monitoring.yaml ps
```

### 5. Access the services

- **Prometheus**: http://192.168.2.15:9090
- **Grafana**: http://192.168.2.15:3000
  - Default credentials: `admin` / `admin`
  - Change password on first login

## Configuration

### Prometheus Configuration (prometheus.yml)

The `prometheus.yml` file defines:
- **Global settings**: Scrape interval (15s) and evaluation interval (15s)
- **Scrape configs**: Job definitions for each monitored target

**Current jobs:**
- `prometheus` - Prometheus itself
- `node-bwmonitor` - Node exporter on bwmonitor (192.168.2.15:9100)
- `node-proxmox` - Proxmox host metrics (192.168.2.45:9100)
- `windows-blackwood` - Windows exporter on BLACKWOOD (192.168.2.5:9182)
- `windows-whitewood` - Windows exporter on WHITEWOOD (192.168.2.50:9182)
- `nginx-proxy-sea1` - Nginx exporter on Vultr proxy (45.76.241.232:9113)

**To add a new target:**

```yaml
  - job_name: 'my-new-service'
    static_configs:
      - targets: ['192.168.x.x:9100']
        labels:
          instance: 'friendly-name'
          service: 'service-type'
```

### Alerts (alerts.yml)

Current alert rules:
- **HighCPUUsage** - Warns when CPU > 80% for 5 minutes
- **HighMemoryUsage** - Warns when memory > 80% for 5 minutes
- **LowDiskSpace** - Critical when disk < 10% free
- **ServiceDown** - Critical when any service is unreachable for 2 minutes

**To modify alerts:**

Edit `~/monitoring/config/prometheus/alerts.yml` and restart:
```bash
docker compose restart prometheus
```

### Grafana Dashboard

The included "Infrastructure Monitoring" dashboard displays:

1. **Service Status Overview** - Shows if all scrape targets are reachable
2. **CPU Usage by Instance** - Time-series of CPU utilization per target
3. **Memory Usage by Instance** - Time-series of memory utilization per target
4. **Disk Usage by Instance** - Time-series of disk utilization per device
5. **Network I/O by Instance** - Transmit and receive bytes per interface
6. **System Load Average** - 1m, 5m, 15m load averages

**Customizing the dashboard:**

1. Access Grafana: http://192.168.2.15:3000
2. Open the "Infrastructure Monitoring" dashboard
3. Click **Edit** (pencil icon)
4. Modify panels:
   - Change metrics in the PromQL query
   - Adjust thresholds and colors
   - Resize or reorder panels
5. Click **Save** when done

**Add new panels:**

1. Click **Add** → **Add Panel**
2. Select a visualization type (Graph, Stat, Gauge, etc.)
3. In the **Query** section, enter a PromQL expression
4. Example queries:
   ```promql
   # HTTP requests per second on nginx
   rate(nginx_http_requests_total[5m])
   
   # PostgreSQL connections
   pg_stat_activity_count
   
   # Docker container stats
   container_memory_usage_bytes
   ```

## Common PromQL Queries

### System Metrics

```promql
# CPU usage percentage
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Memory usage percentage
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# Disk usage percentage
(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100

# Network receive rate (bytes/sec)
rate(node_network_receive_bytes_total[5m])

# Uptime in days
node_boot_time_seconds / 86400

# Process count
node_processes_running
```

### Service Checks

```promql
# Check if targets are up (1 = up, 0 = down)
up

# Count of up targets per job
count by (job) (up == 1)

# Percentage of targets up per job
(count by (job) (up == 1) / count by (job) (up)) * 100
```

### Advanced

```promql
# Rate of change
rate(metric[5m])

# Aggregation over time
increase(metric[1h])

# Filtering by labels
metric{instance="192.168.2.15"}

# Multiple conditions
up{job=~"node-.*", instance!="192.168.2.1"}
```

## Troubleshooting

### Services won't start
```bash
# Check logs
docker compose logs prometheus
docker compose logs grafana

# Ensure config files exist
ls -la ~/monitoring/config/prometheus/
ls -la ~/monitoring/config/grafana/provisioning/
```

### Targets showing as down in Prometheus
1. Check target is actually running:
   ```bash
   curl http://192.168.x.x:9100/metrics
   ```
2. Verify network connectivity:
   ```bash
   ping 192.168.x.x
   ```
3. Check Prometheus config has correct hostname/IP:
   ```bash
   cat ~/monitoring/config/prometheus/prometheus.yml
   ```

### Grafana dashboard empty
1. Wait 30 seconds for metrics to be scraped
2. Check data source in Grafana: **Settings** → **Data Sources**
3. Click "Prometheus" and verify URL is correct
4. Run a test query in PromQL

### Need to reload config without restart
```bash
# Send SIGHUP to reload config files
docker exec prometheus kill -HUP 1
```

## Monitoring the Monitors

The stack monitors itself:
- Prometheus scrapes its own metrics
- Node exporter on the bwmonitor VM provides system stats
- Grafana visualizes all collected metrics

## Backup and Restore

### Backup Prometheus data
```bash
docker exec prometheus tar -czf /prometheus/backup.tar.gz /prometheus/
scp -r bernie@192.168.2.15:~/monitoring/prometheus_data /backup/
```

### Backup Grafana data
```bash
docker cp grafana:/var/lib/grafana ./grafana_backup/
```

## Security Considerations

**Current setup** (for internal lab only):
- Grafana default credentials: `admin/admin`
- No authentication on Prometheus
- HTTP only (no TLS)

**For production:**
1. Change Grafana password immediately
2. Add authentication to Prometheus (reverse proxy)
3. Enable TLS/SSL
4. Restrict network access
5. Use strong credentials

## Next Steps

1. **Install exporters on target machines:**
   - Windows hosts: Download and run wmi_exporter
   - Proxmox: Install node_exporter
   - Docker containers: Use built-in cadvisor

2. **Add more dashboards:**
   - Import from Grafana dashboards library
   - Create custom dashboards for specific services

3. **Set up alerting:**
   - Integrate with Slack, PagerDuty, or email
   - Configure alert notifications in Grafana

4. **Enable persistence:**
   - Configure Prometheus retention policy
   - Set up Grafana backup schedule

## References

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Node Exporter Metrics](https://github.com/prometheus/node_exporter)
- [PromQL Guide](https://prometheus.io/docs/prometheus/latest/querying/basics/)
