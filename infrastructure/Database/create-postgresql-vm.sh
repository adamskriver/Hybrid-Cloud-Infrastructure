#!/bin/bash

# Usage: ./create-postgresql-vm.sh ProjectName 192.168.2.XX [VM_ID]
# If VM_ID is not provided, the script will automatically find the next available ID in the 300+ range

# Check arguments
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
    echo "Usage: $0 ProjectName IP_Address [VM_ID]"
    echo "  VM_ID is optional. If not provided, the next available ID in the 300+ range will be used."
    exit 1
fi

PROJECT_NAME=$1
IP_ADDRESS=$2
TEMPLATE_ID=300  # Using the 300 range for database templates

# Check if VM_ID was provided as third argument
if [ "$#" -eq 3 ]; then
    # Validate that the provided VM_ID is a number
    if [[ ! $3 =~ ^[0-9]+$ ]]; then
        echo "Error: VM_ID must be a number"
        exit 1
    fi
    NEW_VM_ID=$3
    echo "Using manually specified VM ID: $NEW_VM_ID"
else
    # Find the next available VM ID in the 300+ range
    if [ -z "$LAST_DB_VM" ]; then
        # If no VMs found in 300 range, start at 301 (300 is the template)
        NEW_VM_ID=301
    else
        # Otherwise, use the next number after the last one
        NEW_VM_ID=$((LAST_DB_VM + 1))
    fi
    echo "Auto-assigned VM ID: $NEW_VM_ID"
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

# Check if VM ID already exists
if pvesh get /cluster/resources --type vm | grep -q "vm/$NEW_VM_ID"; then
    echo "Error: VM ID $NEW_VM_ID already exists. Please choose a different ID."
    exit 1
fi

# Clone template to new VM
qm clone $TEMPLATE_ID $NEW_VM_ID --name "$HOSTNAME" --full

# Configure Cloud-Init
qm set $NEW_VM_ID --ciuser bernie
qm set $NEW_VM_ID --cipassword "ChangeMe2025!"
qm set $NEW_VM_ID --ipconfig0 "ip=$IP_ADDRESS/24,gw=192.168.2.1"
qm set $NEW_VM_ID --nameserver "8.8.8.8 1.1.1.1"
qm set $NEW_VM_ID --searchdomain "local"
qm set $NEW_VM_ID --name "$HOSTNAME"
qm set $NEW_VM_ID --hostname "$HOSTNAME"

# Add custom cloud-init config with variable substitution
qm set $NEW_VM_ID --cicustom "user=local:snippets/postgresql-config.yml"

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