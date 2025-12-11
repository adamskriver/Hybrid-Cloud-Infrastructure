# PostgreSQL VM Template Setup on Proxmox (VM ID: 300)

# Organization: 100-199 General purpose, 200-299 Content delivery, 300-399 Database

## Step 0: Verify Ubuntu ISO Availability

- Check if Ubuntu ISO is available:
  ls -l /var/lib/vz/template/iso/
- If Ubuntu 24.04 ISO is not available, download it:
  cd /var/lib/vz/template/iso/
  wget <https://releases.ubuntu.com/24.04.3/ubuntu-24.04.3-live-server-amd64.iso>

## Step 1: Create PostgreSQL Template VM

- Create new VM with ID 300:
  qm create 300 --name postgresql-template --memory 2048 --cores 2 --net0 virtio,bridge=vmbr0
- Configure storage:
  qm set 300 --scsi0 local-zfs:20
  qm set 300 --ide0 local-zfs:cloudinit
- Add Ubuntu ISO:
  qm set 300 --ide2 local:iso/ubuntu-24.04.3-live-server-amd64.iso,media=cdrom
- Configure boot order:
  qm set 300 --boot 'order=ide2;scsi0' --bootdisk scsi0
- Configure cloud-init and agent support:
  # Use VGA console for installation - DO NOT add serial console until after installation
  qm set 300 --vga std
  qm set 300 --agent enabled=1
  qm set 300 --ostype l26
  qm set 300 --citype nocloud
- Start VM and complete Ubuntu installation:
  qm start 300
  # Use the Proxmox web console (VNC) to run through the Ubuntu installer
  # NOTE: If you get "starting serial terminal on interface serial0", the VM is misconfigured
  # Make sure NO serial console is configured during initial Ubuntu installation

## Troubleshooting: Fix Serial Terminal Issue

If you see "starting serial terminal on interface serial0" when starting the VM:

1. Stop the VM:
   qm stop 300

2. Remove serial console configuration:
   qm set 300 --delete serial0

3. Ensure VGA is properly set:
   qm set 300 --vga std

4. Restart the VM:
   qm start 300

5. Access via Proxmox web console (not SSH) to complete Ubuntu installation

## Step 2: Configure Ubuntu (After Installation)

- Update system:
  sudo apt update && sudo apt upgrade -y
- Install PostgreSQL and required packages:
  sudo apt install -y postgresql postgresql-contrib cloud-init qemu-guest-agent python3-pip
- Install utilities:
  sudo apt install -y net-tools htop vim ufw
- Configure PostgreSQL:
  sudo -u postgres createuser --superuser bernie
- Clean system for templating:
  sudo rm /etc/machine-id /var/lib/dbus/machine-id
  sudo touch /etc/machine-id
  sudo ln -s /etc/machine-id /var/lib/dbus/machine-id
  sudo cloud-init clean --logs
  sudo rm -f /etc/ssh/ssh_host_*
- Shutdown:
  sudo shutdown -h now

## Step 3: Convert to Template

- On Proxmox host:
  qm template 300

## Step 4: Create PostgreSQL Cloud-Init Config

- Create snippets directory if needed:
  mkdir -p /var/lib/vz/snippets
- Create PostgreSQL config file:
  nano /var/lib/vz/snippets/postgresql-config.yml

# Paste this into the file

# cloud-config
write_files:

- path: /etc/postgresql/16/main/postgresql.conf.custom
    content: |
      listen_addresses = '*'
    permissions: '0644'
  
- path: /etc/postgresql/16/main/pg_hba.conf.custom
    content: |
      host    all             all             192.168.2.0/24          md5
    permissions: '0644'
  
- path: /usr/local/bin/setup-postgres.sh
    content: |
      #!/bin/bash
      set -e

    # Get variables

      DB_NAME=${DB_NAME:-projectdb}
      DB_USER=${DB_USER:-projectuser}
      DB_PASSWORD=${DB_PASSWORD:-SecurePass2025!}

    # Apply custom PostgreSQL config

      cat /etc/postgresql/16/main/postgresql.conf.custom >> /etc/postgresql/16/main/postgresql.conf
      cat /etc/postgresql/16/main/pg_hba.conf.custom >> /etc/postgresql/16/main/pg_hba.conf

    # Create database and user

      sudo -u postgres psql -c "CREATE DATABASE $DB_NAME;"
      sudo -u postgres psql -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASSWORD';"
      sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;"

    # Configure firewall

      ufw allow 5432/tcp
      ufw allow ssh
      ufw --force enable

    # Restart PostgreSQL

      systemctl restart postgresql

    # Create a summary file

    cat > /home/bernie/database-info.txt << INFO
      PostgreSQL Database Info
      ========================

      Hostname: $(hostname)
      IP Address: $(hostname -I | cut -d' ' -f1)
      Database Name: $DB_NAME
      Database User: $DB_USER
      Database Password: $DB_PASSWORD
      Connection String: postgresql://$DB_USER:$DB_PASSWORD@$(hostname -I | cut -d' ' -f1):5432/$DB_NAME

      Created: $(date)
      INFO

    # Set ownership of the file

      chown bernie:bernie /home/bernie/database-info.txt

      echo "PostgreSQL setup complete!"
    permissions: '0755'

runcmd:

- 'chmod +x /usr/local/bin/setup-postgres.sh'
- '/usr/local/bin/setup-postgres.sh'

## Step 5: Create VM Deployment Script

- Create script file:
  nano /root/create-postgresql-vm.sh

# Paste this content

# !/bin/bash

# Usage: ./create-postgresql-vm.sh ProjectName 192.168.2.XX

# Check arguments

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 ProjectName IP_Address"
    exit 1
fi

PROJECT_NAME=$1
IP_ADDRESS=$2
TEMPLATE_ID=300  # Using the 300 range for database templates

# Find the next available VM ID in the 300+ range
LAST_DB_VM=$(pvesh get /cluster/resources --type vm | grep -o "vm/[0-9]*" | grep -o "[0-9]*" | sort -n | grep -E "^3[0-9]{2}$" | tail -1)
if [ -z "$LAST_DB_VM" ]; then
    # If no VMs found in 300 range, start at 301 (300 is the template)
    NEW_VM_ID=301
else
    # Otherwise, use the next number after the last one
    NEW_VM_ID=$((LAST_DB_VM + 1))
fi

HOSTNAME="${PROJECT_NAME}PostgreSQL"
DB_NAME="${PROJECT_NAME,,}db"
DB_USER="${PROJECT_NAME,,}user"
DB_PASSWORD="${PROJECT_NAME}DB2025!"

echo "Creating new PostgreSQL VM for $PROJECT_NAME"
echo "VM ID: $NEW_VM_ID"
echo "Hostname: $HOSTNAME"
echo "IP: $IP_ADDRESS"
echo "Database: $DB_NAME"
echo "User: $DB_USER"

# Clone template to new VM

qm clone $TEMPLATE_ID $NEW_VM_ID --name "$HOSTNAME" --full

# Configure Cloud-Init

qm set $NEW_VM_ID --ciuser bernie
qm set $NEW_VM_ID --cipassword "ChangeMe2025!"
qm set $NEW_VM_ID --ipconfig0 "ip=$IP_ADDRESS/24,gw=192.168.2.1"
qm set $NEW_VM_ID --nameserver "8.8.8.8 1.1.1.1"
qm set $NEW_VM_ID --searchdomain "local"

# Add custom cloud-init config with variable substitution

qm set $NEW_VM_ID --cicustom "user=snippets:postgresql-config.yml"

# Set environment variables for the VM

qm set $NEW_VM_ID --ciextraconfig "DB_NAME=$DB_NAME,DB_USER=$DB_USER,DB_PASSWORD=$DB_PASSWORD"

# Start the VM

qm start $NEW_VM_ID

echo "Virtual Machine creation initiated!"
echo
echo "Connection details (after setup completes):"
echo "SSH: ssh bernie@$IP_ADDRESS"
echo "PostgreSQL: postgresql://$DB_USER:$DB_PASSWORD@$IP_ADDRESS:5432/$DB_NAME"
echo
echo "Wait a few minutes for setup to complete."

- Make script executable:
  chmod +x /root/create-postgresql-vm.sh

## Step 6: Create a New VM from Template

- Create PostgreSQL VM for Force Chords:
  ./create-postgresql-vm.sh ForceChords 192.168.2.48

## Note on PostgreSQL 16 vs 14

If Ubuntu 24.04 installs PostgreSQL 16 instead of 14, adjust path in cloud-init script:
/etc/postgresql/14/main/ → /etc/postgresql/16/main/
