# Prometheus Job Name Update - Summary

## Changes Made

Updated Prometheus job names to follow consistent naming convention:

### Previous Configuration ❌
```yaml
- job_name: 'BLACKWOOD'
  static_configs:
    - targets: ['192.168.2.5:9182']
      labels:
        instance: 'BLACKWOOD'

- job_name: 'WHITEWOOD'
  static_configs:
    - targets: ['192.168.2.50:9182']
      labels:
        instance: 'WHITEWOOD'
```

### New Configuration ✅
```yaml
- job_name: 'gpu-blackwood'
  static_configs:
    - targets: ['192.168.2.5:9182']
      labels:
        instance: 'blackwood'
        service: 'gpu'

- job_name: 'gpu-whitewood'
  static_configs:
    - targets: ['192.168.2.50:9182']
      labels:
        instance: 'whitewood'
        service: 'gpu'
```

## Naming Convention

All Prometheus job names now follow this pattern:
- **Lowercase**: `gpu-blackwood` instead of `BLACKWOOD`
- **Descriptive**: Includes service type prefix (`gpu-`, `node-`, `nginx-`)
- **Consistent labels**: Added `service` label for better categorization
- **Hyphen-separated**: `gpu-blackwood` matches pattern like `nginx-proxy-sea1`

## Current Job Inventory

| Job Name | Target | Service | Instance |
|----------|--------|---------|----------|
| `prometheus` | localhost:9090 | Prometheus | localhost |
| `node-bwmonitor` | 192.168.2.15:9100 | Node Exporter | bwmonitor |
| `node-proxmox` | 192.168.2.45:9100 | Node Exporter | proxmox |
| `gpu-blackwood` | 192.168.2.5:9182 | GPU Exporter | blackwood |
| `gpu-whitewood` | 192.168.2.50:9182 | GPU Exporter | whitewood |
| `nginx-proxy-sea1` | 45.76.241.232:9113 | Nginx Exporter | proxy-sea1 |

## Files Updated

1. ✅ **Local Config**: `cloud/config/prometheus/prometheus.yml`
2. 📤 **Uploaded to Server**: `/tmp/prometheus.yml` on 192.168.2.15
3. 📝 **Update Script**: `cloud/update_prometheus_config.sh` created

## Deployment Instructions

The updated configuration file is ready on the server. To apply it:

```bash
# SSH to bwmonitor
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.15

# Make the script executable and run it with sudo
chmod +x /tmp/update_prometheus_config.sh
sudo /tmp/update_prometheus_config.sh
```

### What the Script Does

1. ✓ Copies `/tmp/prometheus.yml` → `/etc/prometheus/prometheus.yml`
2. ✓ Sets correct ownership (root:root) and permissions (644)
3. ✓ Restarts the Prometheus Docker container
4. ✓ Verifies Prometheus is running
5. ✓ Displays verification URLs

### Verification

After running the script, verify the changes:

1. **Web UI**: http://192.168.2.15:9090
2. **Check Targets**: http://192.168.2.15:9090/targets
   - Look for `gpu-blackwood` and `gpu-whitewood` (should be UP)
   - Verify `nginx-proxy-sea1` is also present

3. **Query Examples**:
   ```promql
   # GPU metrics from blackwood
   {job="gpu-blackwood"}
   
   # GPU metrics from whitewood
   {job="gpu-whitewood"}
   
   # All GPU metrics
   {service="gpu"}
   ```

## Impact on Existing Dashboards

⚠️ **Important**: If you have existing Grafana dashboards that query the old job names, they will need to be updated:

### Old Queries (Won't Work)
```promql
{job="BLACKWOOD"}
{instance="BLACKWOOD"}
```

### New Queries (Correct)
```promql
{job="gpu-blackwood"}
{instance="blackwood"}
# Or use the service label
{service="gpu", instance="blackwood"}
```

## Benefits of This Change

✨ **Consistency**: All jobs follow the same naming pattern
🏷️ **Better Organization**: Service labels make it easy to filter by type
🔍 **Clarity**: Lowercase names are easier to read and type
📊 **Future-Proof**: Scalable pattern for adding more services

## Next Steps

1. Run the update script on 192.168.2.15 (see Deployment Instructions above)
2. Verify all targets are UP in Prometheus
3. Update any existing Grafana dashboards that reference old job names
4. Test queries in Prometheus to ensure metrics are still accessible

## Rollback (If Needed)

If you need to rollback, the previous configuration had:
```yaml
job_name: 'BLACKWOOD' # Target: 192.168.2.5:9182
job_name: 'WHITEWOOD' # Target: 192.168.2.50:9182
```

Simply restore the old prometheus.yml and restart Prometheus.
