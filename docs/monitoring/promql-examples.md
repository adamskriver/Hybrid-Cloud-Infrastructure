# PromQL Query Examples for Infrastructure Monitoring

This file contains useful PromQL queries organized by category. Copy these directly into Grafana panels.

## Service & Target Health

### Check if a specific target is up
```promql
up{instance="192.168.2.15"}
```

### Count of healthy targets
```promql
count(up == 1)
```

### Count of unhealthy targets
```promql
count(up == 0)
```

### Percentage of targets that are up
```promql
(count(up == 1) / count(up)) * 100
```

### Check specific job status
```promql
up{job="node-bwmonitor"}
```

## CPU Metrics

### CPU usage percentage (all cores)
```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

### CPU usage per instance (detail)
```promql
100 - (avg by (instance) (irate(node_cpu_seconds_total{mode="idle"}[1m])) * 100)
```

### CPU usage per core
```promql
100 - (rate(node_cpu_seconds_total{mode="idle"}[5m]) * 100)
```

### System CPU (non-idle modes)
```promql
rate(node_cpu_seconds_total{mode!="idle"}[5m]) * 100
```

### User mode CPU time
```promql
rate(node_cpu_seconds_total{mode="user"}[5m]) * 100
```

### System mode CPU time
```promql
rate(node_cpu_seconds_total{mode="system"}[5m]) * 100
```

## Memory Metrics

### Memory usage percentage
```promql
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

### Memory used in bytes
```promql
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes
```

### Memory available in bytes
```promql
node_memory_MemAvailable_bytes
```

### Memory free in bytes
```promql
node_memory_MemFree_bytes
```

### Swap usage percentage
```promql
(1 - (node_memory_SwapFree_bytes / node_memory_SwapTotal_bytes)) * 100
```

### Swap usage in bytes
```promql
node_memory_SwapTotal_bytes - node_memory_SwapFree_bytes
```

### Memory by type (breakdown)
```promql
node_memory_MemTotal_bytes - node_memory_MemFree_bytes
```

## Disk Metrics

### Disk usage percentage per device
```promql
(1 - (node_filesystem_avail_bytes{fstype!~"tmpfs"} / node_filesystem_size_bytes{fstype!~"tmpfs"})) * 100
```

### Disk used in bytes
```promql
node_filesystem_size_bytes{fstype!~"tmpfs"} - node_filesystem_avail_bytes{fstype!~"tmpfs"}
```

### Disk available in bytes
```promql
node_filesystem_avail_bytes{fstype!~"tmpfs"}
```

### Disk total size in bytes
```promql
node_filesystem_size_bytes{fstype!~"tmpfs"}
```

### Disk read rate (bytes/sec)
```promql
rate(node_disk_read_bytes_total[5m])
```

### Disk write rate (bytes/sec)
```promql
rate(node_disk_written_bytes_total[5m])
```

### Disk I/O operations per second
```promql
rate(node_disk_reads_completed_total[5m]) + rate(node_disk_writes_completed_total[5m])
```

### Disk utilization percentage
```promql
rate(node_disk_io_time_seconds_total[5m]) * 100
```

## Network Metrics

### Network bytes received (per 5 minutes)
```promql
rate(node_network_receive_bytes_total[5m])
```

### Network bytes transmitted (per 5 minutes)
```promql
rate(node_network_transmit_bytes_total[5m])
```

### Total network I/O (combined RX + TX)
```promql
rate(node_network_receive_bytes_total[5m]) + rate(node_network_transmit_bytes_total[5m])
```

### Network packets received
```promql
rate(node_network_receive_packets_total[5m])
```

### Network packets transmitted
```promql
rate(node_network_transmit_packets_total[5m])
```

### Network errors received
```promql
rate(node_network_receive_errs_total[5m])
```

### Network errors transmitted
```promql
rate(node_network_transmit_errs_total[5m])
```

### Dropped packets received
```promql
rate(node_network_receive_drop_total[5m])
```

### Network by device (filter)
```promql
rate(node_network_receive_bytes_total{device="eth0"}[5m])
```

## Load Average

### 1-minute load average
```promql
node_load1
```

### 5-minute load average
```promql
node_load5
```

### 15-minute load average
```promql
node_load15
```

### Load average as percentage of CPU count
```promql
(node_load1 / on(instance) count(count by (instance, cpu) (node_cpu_seconds_total))) * 100
```

## Process Metrics

### Number of processes running
```promql
node_processes_running
```

### Total number of processes
```promql
node_processes_state_running + node_processes_state_sleeping + node_processes_state_zombie
```

### Number of zombie processes
```promql
node_processes_state_zombie
```

### Context switches per second
```promql
rate(node_context_switches_total[5m])
```

### Processes forked per second
```promql
rate(node_processes_forks_total[5m])
```

## System Metrics

### System uptime (in days)
```promql
node_boot_time_seconds / 86400
```

### System uptime (in hours)
```promql
(time() - node_boot_time_seconds) / 3600
```

### Time since last boot
```promql
time() - node_boot_time_seconds
```

### System entropy
```promql
node_entropy_available_bits
```

### File descriptors used
```promql
node_filefd_allocated
```

### File descriptors maximum
```promql
node_filefd_maximum
```

## Multi-Instance Aggregations

### Average CPU across all instances
```promql
avg(100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100))
```

### Maximum memory usage across all instances
```promql
max((1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100)
```

### Top 5 instances by CPU usage
```promql
topk(5, 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100))
```

### Top 5 instances by memory usage
```promql
topk(5, (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100)
```

### Bottom 5 instances by disk available
```promql
bottomk(5, node_filesystem_avail_bytes)
```

## Rate and Increase Functions

### CPU user time increase over 1 hour
```promql
increase(node_cpu_seconds_total{mode="user"}[1h])
```

### Memory pages swapped in per second
```promql
rate(node_vmstat_pswpin[5m])
```

### Memory pages swapped out per second
```promql
rate(node_vmstat_swpout[5m])
```

### Page faults per second
```promql
rate(node_vmstat_pgfault[5m])
```

## Filtering and Matching

### Specific instance only
```promql
metric{instance="192.168.2.15"}
```

### Multiple instances (OR)
```promql
metric{instance=~"192.168.2.15|192.168.2.20"}
```

### Exclude specific instance
```promql
metric{instance!="192.168.2.1"}
```

### Specific job
```promql
up{job="node-bwmonitor"}
```

### Exclude tmpfs filesystems
```promql
node_filesystem_avail_bytes{fstype!~"tmpfs"}
```

### Only network interfaces (exclude loopback)
```promql
rate(node_network_receive_bytes_total{device!="lo"}[5m])
```

## Alert-Worthy Thresholds

### CPU higher than threshold
```promql
(100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)) > 80
```

### Memory higher than threshold
```promql
((1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100) > 85
```

### Disk space lower than threshold (10%)
```promql
(node_filesystem_avail_bytes{fstype!~"tmpfs"} / node_filesystem_size_bytes{fstype!~"tmpfs"}) * 100 < 10
```

### Load average higher than CPU count
```promql
node_load1 > on(instance) count(count by (instance, cpu) (node_cpu_seconds_total))
```

### Network errors increasing
```promql
rate(node_network_receive_errs_total[5m]) > 0 or rate(node_network_transmit_errs_total[5m]) > 0
```

## Tips for Using These Queries

1. **Copy and Paste**: Simply copy any query and paste it into a Grafana panel
2. **Customize Labels**: Replace instance IPs or job names with your actual targets
3. **Adjust Time Ranges**: Change `[5m]` to `[1m]`, `[1h]`, etc. as needed
4. **Combine Queries**: Use multiple queries in one panel by adding different ref IDs (A, B, C, etc.)
5. **Use Math**: Add `/1024/1024` to convert bytes to MB, etc.
6. **Format Output**: Metrics can be formatted as percentages, bytes, seconds, etc. using Grafana's field settings

## Examples

### Combined CPU and Memory panel
```promql
# Query A - CPU Usage
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Query B - Memory Usage  
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

### Network throughput by device
```promql
# Query A - RX
rate(node_network_receive_bytes_total{device!="lo"}[5m])

# Query B - TX
rate(node_network_transmit_bytes_total{device!="lo"}[5m])
```

### System health check
```promql
# Query A - Targets up
up

# Query B - CPU usage
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Query C - Memory usage
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```
