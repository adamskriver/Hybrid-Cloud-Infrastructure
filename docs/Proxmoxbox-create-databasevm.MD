# Creating a PostgreSQL VM on Proxmox using `create-postgresql-vm.sh`

This document outlines the process for deploying a new PostgreSQL virtual machine on a Proxmox VE server using the `create-postgresql-vm.sh` script. This script automates the VM creation and initial PostgreSQL setup using cloud-init.

## 1. Purpose of the Script

The `create-postgresql-vm.sh` script is designed to streamline the deployment of a Debian-based VM with PostgreSQL pre-configured. It leverages Proxmox's `qm create` and `qm importdisk` commands, along with cloud-init, to:

* Create a new virtual machine.
* Import a base cloud-init image.
* Attach a cloud-init drive with custom configuration.
* Configure PostgreSQL with specified settings (listen address, ports, user, database).
* Set up firewall rules (UFW).
* Create a dedicated user (`bernie`) with SSH access.
* Generate a `database-info.txt` file on the VM for quick reference.

## 2. Prerequisites

Before running the script, ensure you have the following:

* **Proxmox VE Server:** Access to a running Proxmox VE instance.
* **Base Cloud-Init Image:** A Debian 12 (Bookworm) cloud-init image imported into Proxmox. This is typically named something like `debian-12-generic-amd64-cloud.qcow2`. Ensure it's available in your storage.
* **`postgresql-config.yml` Snippet:** The cloud-init configuration file (e.g., `postgresql-config.yml`) must be placed in your Proxmox snippet storage. For example, if your storage is named `local-lvm` and you have a `snippets` directory, the path would be `/var/lib/vz/snippets/postgresql-config.yml` on the Proxmox host.
* **`create-postgresql-vm.sh` Script:** The script itself, located on your Proxmox host or a machine with `ssh` access to Proxmox.
* **Network Configuration:** Ensure your Proxmox network is configured to provide DHCP or static IP addresses to new VMs.

## 3. Script Usage

### 3.1. Place the `postgresql-config.yml`

Ensure your `postgresql-config.yml` (the corrected version from previous steps) is uploaded to your Proxmox snippet storage.

Example command to upload from your local machine to Proxmox (replace `your_proxmox_ip` and `your_storage_name`):

```bash
# From your local machine
scp /path/to/postgresql-config.yml root@your_proxmox_ip:/var/lib/vz/snippets/postgresql-config.yml
```

### 3.2. Run the [`create-postgresql-vm.sh`](create-postgresql-vm.sh ) Script

Execute the script on your Proxmox host. The script will likely take parameters for the VM ID, VM name, and potentially other settings.

**Example Script (Hypothetical [`create-postgresql-vm.sh`](create-postgresql-vm.sh )):**

```bash
#!/bin/bash

# Usage: ./create-postgresql-vm.sh <VM_ID> <VM_NAME> <STORAGE_NAME> <CLOUD_IMAGE_NAME> <NETWORK_BRIDGE>

VM_ID=$1
VM_NAME=$2
STORAGE_NAME=$3
CLOUD_IMAGE_NAME=$4
NETWORK_BRIDGE=$5

if [ -z "$VM_ID" ] || [ -z "$VM_NAME" ] || [ -z "$STORAGE_NAME" ] || [ -z "$CLOUD_IMAGE_NAME" ] || [ -z "$NETWORK_BRIDGE" ]; then
  echo "Usage: $0 <VM_ID> <VM_NAME> <STORAGE_NAME> <CLOUD_IMAGE_NAME> <NETWORK_BRIDGE>"
  exit 1
fi

echo "Creating VM $VM_NAME (ID: $VM_ID)..."

# 1. Create the VM
qm create $VM_ID --name $VM_NAME --memory 2048 --cores 2 --net0 virtio,bridge=$NETWORK_BRIDGE

# 2. Import the cloud-init image
qm importdisk $VM_ID /var/lib/vz/template/iso/$CLOUD_IMAGE_NAME $STORAGE_NAME

# 3. Attach the imported disk as scsi0
qm set $VM_ID --scsihw virtio-scsi-pci --scsi0 $STORAGE_NAME:vm-$VM_ID-disk-0

# 4. Add a cloud-init drive
qm set $VM_ID --ide2 $STORAGE_NAME:cloudinit

# 5. Set boot disk
qm set $VM_ID --boot c --bootdisk scsi0

# 6. Configure serial console
qm set $VM_ID --serial0 socket --vga serial0

# 7. Configure cloud-init user and snippet
qm set $VM_ID --ciuser bernie --cicustom "user=local:snippets/postgresql-config.yml"

echo "Starting VM $VM_NAME..."
qm start $VM_ID

echo "VM $VM_NAME created and started. Cloud-init will now configure PostgreSQL."
echo "Monitor the VM console in Proxmox for cloud-init progress."
```

**How to run the example script:**

```bash
# Example: Create VM with ID 101, name 'recipe-flow-db', on 'local-lvm' storage,
# using 'debian-12-generic-amd64-cloud.qcow2' image, connected to 'vmbr0'
./create-postgresql-vm.sh 101 recipe-flow-db local-lvm debian-12-generic-amd64-cloud.qcow2 vmbr0
```

Adjust the parameters (`VM_ID`, `VM_NAME`, `STORAGE_NAME`, `CLOUD_IMAGE_NAME`, `NETWORK_BRIDGE`) according to your Proxmox environment.

## 4. Expected Outcome

Upon successful execution of the script:

1. A new VM will be created in your Proxmox environment with the specified ID and name.
2. The VM will boot, and cloud-init will begin its configuration process.
3. **PostgreSQL Installation:** PostgreSQL 16 will be installed and configured according to `postgresql.conf.custom` and `pg_hba.conf.custom`.
4. **Database and User:** A database named `projectdb` (or your specified `DB_NAME`) and a user `projectuser` (or `DB_USER`) with the password `SecurePass2025!` (or `DB_PASSWORD`) will be created.
5. **Firewall:** UFW will be configured to allow SSH (port 22) and PostgreSQL (port 5432) traffic.
6. **SSH User:** The `bernie` user will be created with your provided SSH key for secure access.
7. **Info File:** A file named `/home/bernie/database-info.txt` will be created on the VM, containing essential connection details for PostgreSQL and SSH.

## 5. Post-Creation Steps

1. **Monitor Cloud-Init:** Access the VM's console in the Proxmox web interface to monitor the cloud-init process. You should see output indicating PostgreSQL setup progress.
2. **SSH into the VM:** Once cloud-init completes, you can SSH into the VM using the `bernie` user and the IP address assigned to the VM.
    ```bash
    ssh bernie@<VM_IP_ADDRESS>
    ```
3. **Retrieve Database Info:** After logging in, you can view the database connection details:
    ```bash
    cat /home/bernie/database-info.txt
    ```
4. **Connect to PostgreSQL:** Use the connection string from `database-info.txt` to connect to your PostgreSQL instance from your application or a client tool.

This process provides a repeatable and automated way to provision PostgreSQL instances for your Recipe Flow project.