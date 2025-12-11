# Vultr Reverse Proxy and VPN Hub Architecture

## 1. Purpose and Intent

This document outlines the configuration and purpose of the Vultr cloud server, which acts as a secure, public-facing entry point (a "hub" or "bastion host") for a private home lab.

The primary goals of this architecture are:
- **Security:** Avoid exposing the home network's public IP address and minimize open ports on the home firewall.
- **Cost-Effectiveness:** Use a cheap, low-power cloud VPS for lightweight network tasks while running resource-intensive applications (like AI models) on more powerful home hardware.
- **Flexibility:** Easily add or remove services hosted at home by simply adding a new Nginx configuration file on the cloud hub, without reconfiguring the firewall.
- **Stability:** Provide a static, public IP address for all services, even if the home internet's public IP changes.

## 2. Vultr Server Details

- **Provider:** Vultr
- **Plan:** VHP-1c-1gb (High Performance, 1 CPU, 1 GB RAM)
- **Public IP Address:** `45.76.241.232`
- **Operating System:** Debian 12 (Bookworm)
- **SSH Login:**
  ```bash
  ssh -i $HOME\.ssh\id_rsa_cloud root@45.76.241.232
  ```

## 3. System Architecture and Traffic Flow

The system uses a "hub-and-spoke" model connected by a WireGuard VPN tunnel.

- **The Hub (Vultr Server):**
  - Runs **Nginx** as a reverse proxy.
  - Terminates all **SSL/TLS** connections (managed by **Certbot**).
  - Acts as a **WireGuard peer (client)**, connecting to the home network.

- **The Spokes (Home Lab):**
  - The **UniFi Express gateway** acts as the **WireGuard server (endpoint)**.
  - Powerful local servers host the actual applications (Open WebUI, Emby, etc.).

## 3. Home Lab Infrastructure

### 3.1 Proxmox Hypervisor and VM Templates

The home lab runs on Proxmox VE, which hosts both the application VMs and provides template-based VM deployment capabilities.

#### PostgreSQL Template (VM ID: 300)

A standardized PostgreSQL template has been created to rapidly deploy database servers for new projects:

- root@proxbox:~# ./create-postgresql-vm.sh RecipeFlow 192.168.2.49 302
- **Template Name:** `postgresql-template`
- **Base OS:** Ubuntu 24.04 LTS
- **PostgreSQL Version:** 16
- **Template ID:** 300 (Database template range: 300-399)
- **Storage:** ZFS pool (`local-zfs`)
- **Authentication:** SSH key-based (`id_rsa_cloud` key)

**Template Features:**

- Pre-installed PostgreSQL 16 with optimized configuration
- Cloud-init enabled for automated project-specific setup
- Firewall pre-configured (PostgreSQL port 5432, SSH)
- Automated database and user creation
- Connection info file generation

**Quick Deployment Commands:**

```bash
# Get next available VM ID
NEW_VM_ID=$(pvesh get /cluster/nextid)

# Clone template for new project
qm clone 300 $NEW_VM_ID --name "ProjectNamePostgreSQL" --full

# Configure cloud-init
qm set $NEW_VM_ID --ciuser bernie
qm set $NEW_VM_ID --cipassword "ChangeMe2025!"
qm set $NEW_VM_ID --ipconfig0 "ip=192.168.2.XX/24,gw=192.168.2.1"
qm set $NEW_VM_ID --nameserver "192.168.2.1 1.1.1.1"
qm set $NEW_VM_ID --cicustom "user=local:snippets/postgresql-config.yml"

# Start the VM
qm start $NEW_VM_ID
```

**SSH Access to Template-based VMs:**

```bash
# Using the cloud SSH key
ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.XX

# Or add key to SSH agent for automatic authentication
ssh-add ~/.ssh/id_rsa_cloud
ssh bernie@192.168.2.XX
```

**Updating the PostgreSQL Template:**

To update the template with OS patches and PostgreSQL updates:

1. **Convert template to VM** (via Proxmox web UI or CLI):
   ```bash
   # SSH to Proxmox hypervisor
   ssh root@192.168.2.45
   
   # Convert template 300 to editable VM (remove template flag)
   qm set 300 --template 0
   ```

2. **Start the template VM:**
   ```bash
   qm start 300
   ```

3. **Access the VM** (use Proxmox console since template may not have networking):
   - Use Proxmox web interface: https://192.168.2.45:8006
   - Navigate to VM 300 and open Console

4. **Fix network configuration if needed:**
   ```bash
   # Check current network status and interface names
   ip link show
   ip addr show
   ip route show
   
   # Check if any interfaces are down that should be up
   for i in $(ls /sys/class/net/ | grep -v lo); do echo "$i: $(cat /sys/class/net/$i/operstate)"; done
   
   # If seeing "Error: Nexthop has invalid gateway", try this approach:
   # First, ensure interface is up
   sudo ip link set dev ens18 up
   
   # Then assign IP without routing yet
   sudo ip addr flush dev ens18
   sudo ip addr add 192.168.2.99/24 dev ens18
   
   # Add route separately, being explicit with interface
   sudo ip route add 192.168.2.0/24 dev ens18
   sudo ip route add default via 192.168.2.1
   
   # Test connectivity (try local gateway first)
   ping -c 3 192.168.2.1
   ping -c 3 8.8.8.8
   ```
   
   **If network configuration still fails, check Proxmox vNIC settings:**
   - In Proxmox UI, check VM 300's hardware configuration
   - **Important:** Look for multiple network interfaces - the screenshot shows you have both "Network Device" and another interface
   - For multiple interfaces, make sure only one has a default gateway
   - Consider removing extra network interfaces if not needed
   - Or if you need multiple interfaces, configure routing priorities properly
   
   **Fix for multiple network interfaces issue:**
   ```bash
   # List all network interfaces
   ip link show
   
   # If you see multiple interfaces (e.g., ens18 AND another like eno1), 
   # decide which one to use for main networking
   
   # For Ubuntu VMs, you can remove the secondary interface (e.g., eno1)
   # by disabling it in netplan:
   sudo nano /etc/netplan/00-installer-config.yaml
   ```
   
   Example netplan file for multiple interfaces:
   ```yaml
   network:
     version: 2
     ethernets:
       ens18:  # Main interface with default route
         dhcp4: false
         addresses: [192.168.2.99/24]
         routes:
          - to: default
            via: 192.168.2.1
         nameservers:
           addresses: [192.168.2.1, 1.1.1.1]
       ens19:  # Secondary interface WITHOUT default route
         dhcp4: false
         addresses: [192.168.3.99/24]
         # No default route specified for this interface
   ```
   
   Apply with:
   ```bash
   sudo netplan apply
   ```
   

5. **Apply updates:**
   ```bash
   sudo apt update && sudo apt upgrade -y
   sudo systemctl restart postgresql
   # Make any additional configuration changes as needed
   ```

6. **Shutdown and convert back to template:**
   ```bash
   sudo shutdown -h now
   # Then on Proxmox host:
   qm template 300
   ```

## 3.2 Application Servers

This section details the individual servers running on the local network that are exposed to the internet via the Vultr reverse proxy.

### a. bwopenwebui (Open WebUI VM)

- **Purpose:** Hosts the Open WebUI Docker container for AI model interaction.
- **Platform:** Ubuntu 24.04 LTS running in a Hyper-V Virtual Machine.
- **Static LAN IP:** `192.168.2.60`
- **SSH Login:**
  ```bash
  ssh -i $HOME\.ssh\id_rsa_cloud bernie@192.168.2.60
  ```
- **Setup:** Configured using the `setup_home_openwebui.sh` script, which installs Docker and deploys the container.

### b. BW2048 (2048 Game VM)

- **Purpose:** Hosts the 2048 game web application, deployed via CI/CD pipeline.
- **Platform:** Ubuntu Server 24.04 LTS running in a Hyper-V Virtual Machine.
- **Static LAN IP:** `192.168.2.63`
- **SSH Login:**
  ```bash
  ssh ubuntu@192.168.2.63
  ```
- **Setup:** Provisioned using PowerShell and cloud-init automation (`create-bw2048-vm.ps1`), with Nginx configured to serve the 2048 game. Deployment is automated via GitHub Actions using SSH key authentication.

### Traffic Flow Example (for ai.9river.online):
```
    User's Browser
          |
          v
   [ The Internet ]
          | (DNS points to Vultr IP: 45.76.241.232)
          v
+------------------------+
| Vultr Server (45.76.241.232) |
|   - Nginx receives request on port 443
|   - Nginx proxies to 192.168.2.60 (Home Server IP)
+------------------------+
          |
          v (Traffic enters encrypted WireGuard Tunnel)
==========================
          |
          v (Tunnel endpoint at home)
+------------------------+
| UniFi Express (Home)   |
|   - WireGuard server receives traffic
|   - Forwards request to the correct internal server
+------------------------+
          |
          v
 [ Open WebUI Server @ 192.168.2.60 ]
```

### Traffic Flow Example (for 2048.9river.online):
```
    User's Browser
     |
     v
   [ The Internet ]
     | (DNS points to Vultr IP: 45.76.241.232)
     v
+------------------------+
| Vultr Server (45.76.241.232) |
|   - Nginx receives request on port 443
|   - Nginx proxies to 192.168.2.63 (BW2048 VM)
+------------------------+
     |
     v (Traffic enters encrypted WireGuard Tunnel)
==========================
     |
     v (Tunnel endpoint at home)
+------------------------+
| UniFi Express (Home)   |
|   - WireGuard server receives traffic
|   - Forwards request to the correct internal server
+------------------------+
     |
     v
 [ BW2048 VM @ 192.168.2.63 ]
```

## 4. Implementation Plan

The Vultr server is configured using a comprehensive setup script (`setup_vultr_debian.sh`) that automates the installation and initial configuration of all necessary software.

### a. Automated Setup via Script:
- System updates and package installation (Nginx, WireGuard, Certbot, Docker).
- Nginx site configuration with placeholders for Certbot.
- Placeholder WireGuard configuration file creation.
- Local firewall (`ufw`) setup.

### b. Manual Configuration Steps:
1.  **Vultr Cloud Firewall:** Configure firewall rules in the Vultr dashboard to allow incoming traffic for SSH (22/TCP), HTTP (80/TCP), HTTPS (443/TCP), and WireGuard (e.g., 51820/UDP).
2.  **DNS Records:** Update all public DNS `A` records (`ai.9river.online`, `emby.9river.online`, etc.) to point to the new Vultr IP `45.76.241.232`.
3.  **WireGuard Keys:**
    - Configure the UniFi Express as a WireGuard server.
    - Copy the public/private keys and IP addresses into the placeholder `/etc/wireguard/wg0.conf` file on the Vultr server.
4.  **Run Certbot:** After the DNS has propagated, run the final Certbot commands in the script to provision SSL certificates.
5.  **Finalize Nginx Proxies:** The script will update the Nginx configs to proxy traffic to the correct internal home IP addresses.

### c. Hosted Services

| Public Domain | Service | Proxied to Home Server IP |
| :--- | :--- | :--- |
| `ai.9river.online` | Open WebUI | `192.168.2.60:8080` |
| `emby.9river.online` | Emby Server | `192.168.2.50:8096` |
| `2048.9river.online` | 2048 Game (BW2048 VM) | `192.168.2.63` |
| `invokeai.9river.online` | InvokeAI Image Platform | `192.168.2.50:9090` |
| ... | *(More services can be added easily)* | ... |
## 4.1 Proxmox Box #1 (Home Lab Hypervisor)

- **SSH Access:**
  ```bash
  ssh root@192.168.2.45
  ```
- **Web Management URL:**
  [https://192.168.2.45:8006](https://192.168.2.45:8006)

## 5. Updating Open WebUI (bwopenwebui)

To update the Open WebUI Docker container on the home lab VM (`bwopenwebui` at `192.168.2.60`):

1. **SSH into the VM:**
  ```bash
  ssh -i $HOME/.ssh/id_rsa_cloud bernie@192.168.2.60
  ```

2. **Stop and remove the old container:**
  ```bash
  sudo docker stop open-webui
  sudo docker rm open-webui
  ```

3. **Pull the latest image:**
  ```bash
  sudo docker pull ghcr.io/open-webui/open-webui:main
  ```

4. **Recreate the container:**
  ```bash
  sudo docker run -d -p 8080:8080 -v /opt/open-webui/data:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main
  ```

5. **Verify the container is running:**
  ```bash
  sudo docker ps
  ```

**Note:** Your data will be preserved as long as you keep the `-v /opt/open-webui/data:/app/backend/data` volume mapping. Only the container is replaced, not the data volume.

## 6. WireGuard Tunnel Incident and Troubleshooting

### Incident Description

On October 1, 2025, the WireGuard VPN tunnel connecting the Vultr proxy server (proxy-sea1) to the home lab network went down unexpectedly. This caused all reverse-proxy services (ai.9river.online, 2048.9river.online, etc.) to become unreachable from the internet, as the Nginx proxy on Vultr could no longer forward traffic to the internal home lab servers.

### Symptoms

- External access to all services failed with connection timeouts
- `wg show` command showed no active interface or peers
- Internal pings to home lab IPs (192.168.2.x) failed
- Nginx service remained running but could not proxy to backend servers

### Root Cause

The tunnel failure was caused by a combination of factors:

1. **Firewall Configuration Issues:** UFW firewall rules were not properly allowing WireGuard traffic on the wg0 interface
2. **Service Restart Issues:** The wg-quick@wg0 systemd service failed to maintain the tunnel connection
3. **Configuration Drift:** Multiple configuration changes during setup led to an inconsistent state

### Troubleshooting Steps

The following systematic approach was used to diagnose and resolve the issue:

1. **Check WireGuard Status:**

   ```bash
   wg show
   ```

   - If no output or "No such device", the interface is down
   - Check for peer information and handshake timestamps

2. **Verify Service Status:**

   ```bash
   sudo systemctl status wg-quick@wg0
   ```

   - Look for failed status or error messages
   - Check journal logs: `sudo journalctl -u wg-quick@wg0 -n 20`

3. **Check Firewall Rules:**

   ```bash
   sudo ufw status
   ```

   - Ensure "Anywhere on wg0 ALLOW Anywhere" rules exist
   - If missing, add: `sudo ufw allow in on wg0`

4. **Restart WireGuard Service:**

   ```bash
   sudo systemctl restart wg-quick@wg0
   ```

   - Monitor status after restart
   - Check `wg show` for interface and peer information

5. **Test Connectivity:**

   ```bash
   ping 192.168.2.1  # Test gateway
   ping 192.168.2.50  # Test specific server
   curl 192.168.2.50:11434  # Test service availability
   ```

6. **Verify Configuration:**

   ```bash
   sudo nano /etc/wireguard/wg0.conf
   ```

   - Check endpoint IP, ports, keys, and allowed IPs
   - Ensure persistent keepalive is set (25 seconds in this case)

7. **Check System Logs:**

   ```bash
   sudo journalctl -u wg-quick@wg0 --since "1 hour ago"
   ```

   - Look for connection attempts, authentication failures, or network issues

8. **Reboot if Necessary:**

   - If service restarts don't resolve: `sudo reboot`
   - Verify tunnel comes up automatically on boot

### Prevention Measures

- **Monitoring:** Implement regular `wg show` checks in cron jobs
- **Persistent Configuration:** Ensure wg0.conf is correctly configured with all required parameters
- **Firewall Persistence:** Verify UFW rules persist across reboots
- **Automated Health Checks:** Consider adding monitoring scripts to alert on tunnel failures

### Lessons Learned

- WireGuard tunnels require careful firewall configuration
- Regular status monitoring prevents extended outages
- Keep detailed configuration backups and change logs
- Test connectivity after any network or firewall changes

This incident highlighted the importance of robust monitoring and quick troubleshooting procedures for critical infrastructure components.

## 7. System Monitoring and Status Dashboard

### Node Terminology

In this architecture, "nodes" refer to the individual servers and services that comprise the home lab infrastructure:

- **Proxy Node:** The Vultr cloud server (proxy-sea1) handling reverse proxy and VPN termination
- **Hypervisor Node:** The Proxmox server managing virtual machines
- **Service Nodes:** Individual VMs or servers hosting specific applications (Open WebUI, 2048 game, Emby, etc.)

### Automated Status Dashboard

A comprehensive status dashboard monitors all system nodes and provides real-time health information. The dashboard is accessible at `https://proxy-sea1.9river.online/status.html` (or similar domain).

#### Dashboard Features

- **Real-time Status:** Ping connectivity and service availability checks
- **Visual Indicators:** Color-coded status (green for healthy, red for issues)
- **Comprehensive Coverage:** Monitors all major nodes and services
- **Auto-refresh:** Updates every 5 minutes via cron job

#### Monitored Nodes and Services

| Node | IP Address | Services Monitored |
|------|------------|-------------------|
| Vultr Proxy | 45.76.241.232 | Nginx, WireGuard, System Load, Disk Usage |
| Proxmox Hypervisor | 192.168.2.45 | Connectivity, Web Interface (8006) |
| Open WebUI VM | 192.168.2.60 | Connectivity, Open WebUI (8080), Ollama API (11434) |
| 2048 Game VM | 192.168.2.63 | Connectivity, Web Service (80) |
| Media Server | 192.168.2.50 | Connectivity, Emby (8096), InvokeAI (9090) |

#### Setup Instructions

1. **Deploy Dashboard Script:**

   ```bash
   # Copy status_dashboard.sh to /usr/local/bin/
   sudo cp status_dashboard.sh /usr/local/bin/
   sudo chmod +x /usr/local/bin/status_dashboard.sh
   ```

2. **Configure Cron Job:**

   ```bash
   # Add to crontab for root user
   sudo crontab -e
   # Add line: */5 * * * * /usr/local/bin/status_dashboard.sh
   ```

3. **Configure Nginx:**

   ```bash
   # Create nginx config for status page
   sudo nano /etc/nginx/sites-available/status.9river.online
   # Add appropriate server block pointing to /var/www/html/status.html
   sudo ln -s /etc/nginx/sites-available/status.9river.online /etc/nginx/sites-enabled/
   sudo nginx -t && sudo systemctl reload nginx
   ```

4. **SSL Certificate:**

   ```bash
   sudo certbot --nginx -d status.9river.online
   ```

#### Automated Updates

System updates on proxy-sea1 can be automated using the `update_proxy.sh` script:

```bash
# Run manual update
./update_proxy.sh

# Or schedule via cron for automatic updates
# Add to crontab: 0 2 * * 0 /path/to/update_proxy.sh  # Weekly on Sunday at 2 AM
```

The update script handles package updates, cleanup, and detects reboot requirements.

## 8. Cloud-Init Troubleshooting

For issues related to cloud-init during VM provisioning, check the following logs on the VM:

```bash
sudo cat /var/log/cloud-init.log
sudo cat /var/log/cloud-init-output.log
```

These logs provide detailed information about the cloud-init process and can help identify configuration or connectivity issues that occurred during the initial setup.

