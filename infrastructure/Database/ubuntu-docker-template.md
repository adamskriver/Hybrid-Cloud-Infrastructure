# Ubuntu Docker VM Template

## Template Information

**Template Name:** `ubuntu-docker-template`  
**Base OS:** Ubuntu 24.04 LTS (Noble)  
**Pre-installed Software:**
- Docker Engine v28.5.1
- Docker Compose v2.40.0
- PostgreSQL client tools
- Standard utilities (curl, wget, git)

**Default Configuration:**
- User: `bernie`
- SSH Key: `id_rsa_cloud`
- Passwordless sudo enabled
- Docker group membership configured

---

## Creating the Template in Proxmox

### Step 1: Stop the VM
The VM (bwmonitor, VMID: check your Proxmox) should already be powered off.

### Step 2: Convert to Template via Proxmox UI
1. In Proxmox web interface, right-click the **bwmonitor** VM
2. Select **"Convert to template"**
3. Confirm the conversion

**OR via CLI on Proxmox host:**
```bash
# SSH into your Proxmox host, then:
qm template <VMID>
```

### Step 3: (Optional) Rename the Template
In Proxmox UI:
1. Select the template
2. Click **"Rename"** 
3. Change name to: `ubuntu-docker-template`

---

## Deploying VMs from Template

### Via Proxmox UI:

1. **Right-click the template** → Select **"Clone"**
2. **Configure the clone:**
   - **Mode:** Full Clone (recommended) or Linked Clone (faster, uses less space)
   - **VM ID:** Auto-assign or choose
   - **Name:** e.g., `bw-postgresql`, `bw-redis`, etc.
   - **Target Storage:** Select your preferred storage
3. **Click "Clone"**
4. **Start the new VM**
5. **Configure the VM** (see Post-Deployment Configuration below)

### Via Proxmox CLI:

```bash
# SSH into Proxmox host
qm clone <TEMPLATE_VMID> <NEW_VMID> --name <NEW_VM_NAME> --full
qm start <NEW_VMID>
```

---

## Post-Deployment Configuration

After cloning and starting the VM, run these commands to configure it:

### 1. Connect to the VM (using old template IP or console)
```powershell
# If using console in Proxmox, or SSH if you know the DHCP IP
ssh -i C:\Users\paul\.ssh\id_rsa_cloud bernie@<CURRENT_IP>
```

### 2. Change Hostname
```bash
sudo hostnamectl set-hostname <NEW_HOSTNAME>
```

### 3. Configure Static IP
Create/edit netplan configuration:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

**Use this template (update IP address):**
```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - <NEW_IP>/24  # e.g., 192.168.2.20/24
      routes:
        - to: default
          via: 192.168.2.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
```

Apply the configuration:
```bash
sudo netplan apply
```

### 4. Regenerate Machine ID
```bash
sudo rm /etc/machine-id
sudo systemd-machine-id-setup
```

### 5. Update SSH Host Keys (Optional but Recommended)
```bash
sudo rm /etc/ssh/ssh_host_*
sudo dpkg-reconfigure openssh-server
```

### 6. Reboot
```bash
sudo reboot
```

---

## Quick Deployment Script

Save this as `configure-new-vm.sh` and run on the new VM:

```bash
#!/bin/bash

# Quick configuration script for VMs cloned from ubuntu-docker-template
# Usage: ./configure-new-vm.sh <hostname> <ip-address>

if [ $# -ne 2 ]; then
    echo "Usage: $0 <hostname> <ip-address>"
    echo "Example: $0 bw-postgresql 192.168.2.20"
    exit 1
fi

NEW_HOSTNAME=$1
NEW_IP=$2

echo "=== Configuring VM ==="
echo "Hostname: $NEW_HOSTNAME"
echo "IP Address: $NEW_IP"
echo ""

# Set hostname
sudo hostnamectl set-hostname $NEW_HOSTNAME

# Configure static IP
sudo tee /etc/netplan/00-installer-config.yaml > /dev/null << EOF
network:
  version: 2
  renderer: networkd
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - $NEW_IP/24
      routes:
        - to: default
          via: 192.168.2.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
EOF

# Apply netplan
sudo netplan apply

# Regenerate machine ID
sudo rm -f /etc/machine-id
sudo systemd-machine-id-setup

# Regenerate SSH host keys
sudo rm -f /etc/ssh/ssh_host_*
sudo dpkg-reconfigure -f noninteractive openssh-server

echo ""
echo "=== Configuration Complete ==="
echo "VM will reboot in 5 seconds..."
sleep 5
sudo reboot
```

---

## Example Deployments

### PostgreSQL Database Server
```bash
# Clone template
qm clone <TEMPLATE_VMID> 201 --name bw-postgresql --full
qm start 201

# Configure
ssh bernie@<TEMP_IP>
./configure-new-vm.sh bw-postgresql 192.168.2.20
```

### Redis Cache Server
```bash
# Clone template
qm clone <TEMPLATE_VMID> 202 --name bw-redis --full
qm start 202

# Configure
ssh bernie@<TEMP_IP>
./configure-new-vm.sh bw-redis 192.168.2.21
```

### Monitoring Stack (Prometheus/Grafana)
```bash
# Clone template
qm clone <TEMPLATE_VMID> 203 --name bw-monitoring --full
qm start 203

# Configure
ssh bernie@<TEMP_IP>
./configure-new-vm.sh bw-monitoring 192.168.2.15
```

---

## Template Maintenance

### Updating the Template

1. **Clone the template** to a temporary VM
2. **Boot and update** packages:
   ```bash
   sudo apt update && sudo apt upgrade -y
   docker pull <commonly-used-images>
   ```
3. **Clean for templating:**
   ```bash
   sudo cloud-init clean --logs --machine-id
   sudo rm -rf /var/lib/cloud/instances
   sudo truncate -s 0 /etc/machine-id
   sudo poweroff
   ```
4. **Convert back to template** or replace the old template

### Recommended Update Schedule
- **Security updates:** Monthly
- **Major Docker updates:** Quarterly
- **OS version upgrades:** Annually or as needed

---

## Troubleshooting

### Can't SSH after deployment
- Check if netplan applied correctly: `ip a`
- Verify gateway: `ip route`
- Check SSH service: `sudo systemctl status ssh`

### Docker not working
- Verify service: `sudo systemctl status docker`
- Check user groups: `groups` (should include 'docker')
- Log out and back in if recently added to docker group

### Network conflicts
- Ensure static IP doesn't conflict with DHCP range
- Verify no duplicate IPs: `nmap -sn 192.168.2.0/24`

---

## Notes

- **Storage:** Template uses minimal space. Full clones create independent copies.
- **Linked Clones:** Faster but depend on template - don't delete the template!
- **Backup:** Always backup the template before major changes
- **Documentation:** Update this file when making template modifications
