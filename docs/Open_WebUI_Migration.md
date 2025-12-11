# Open WebUI Migration Guide: OCI to Home Lab

This document outlines the step-by-step process for migrating the Open WebUI Docker application from a public cloud instance (OCI) to a local virtual machine (Home Lab VM) with zero data loss.

## 1. Migration Overview

The migration follows a secure, three-stage process that uses your local computer as a bridge to transfer the data. The application's state is preserved by packaging the persistent data volume into a compressed archive.

**Migration Path:** `OCI Server` -> `Your Local Computer` -> `Home Lab VM`

### Prerequisites:
- SSH key-based access is configured for both the source (OCI) and destination (Home VM) servers.
- The destination Home VM (`bwopenwebui`) has been created and has Docker installed (e.g., by using the `setup_home_openwebui.sh` script).

---

## 2. The Migration Process

### Part 1: Package the Data (On the Source OCI Server)

First, we connect to the original server to safely stop the application and create a backup of its data.

1.  **Connect to the OCI Server:**
    ```bash
    ssh ubuntu@151.145.32.158
    ```

2.  **Stop the Running Container:** This is a critical safety step to prevent data corruption during the backup process.
    ```bash
    sudo docker stop open-webui
    ```

3.  **Create a Compressed Backup:** Use the `tar` command to create a single compressed archive of the entire data directory. This file will be created in your user's home directory.
    ```bash
    sudo tar -czvf ~/openwebui_backup.tar.gz /opt/open-webui/data
    ```

4.  **Verify the Backup File:** Check that the archive was created successfully.
    ```bash
    ls -lh ~/openwebui_backup.tar.gz
    ```

You can now disconnect from the OCI server.

### Part 2: Transfer the Backup (On Your Local Computer)

Next, use your local computer as a secure bridge to move the data file from the cloud to your home network. Open a new terminal on your local machine for these commands.

1.  **Download from OCI to Your Computer:** Use `scp` (Secure Copy) to pull the backup file from the OCI server.
    ```bash
    # Replace YOUR_OCI_KEY_NAME with the correct private key file
    scp -i ~/.ssh/YOUR_OCI_KEY_NAME ubuntu@151.145.32.158:~/openwebui_backup.tar.gz .
    ```
    *(Note the `.` at the end, which specifies the destination as your current local directory.)*

2.  **Upload from Your Computer to the Home VM:** Use `scp` again to push the downloaded file to your new home VM.
    ```bash
    scp -i ~/.ssh/id_rsa_cloud openwebui_backup.tar.gz bernie@192.168.2.60:~/
    ```

The data is now staged on the destination server, ready for deployment.

### Part 3: Deploy the Data (On the Destination Home VM)

Finally, connect to your new home VM to unpack the data and start the application.

1.  **Connect to the Home VM:**
    ```bash
    ssh -i ~/.ssh/id_rsa_cloud bernie@192.168.2.60
    ```

2.  **Unpack the Backup Data:** Use `tar` to extract the archive. The `-C /` flag is critical as it ensures the files are extracted to their original absolute path (`/opt/open-webui/data`).
    ```bash
    sudo tar -xzvf ~/openwebui_backup.tar.gz -C /
    ```

3.  **Start the Container:** Run the standard `docker run` command to start the Open WebUI application. It will automatically detect and use the data you just restored.
    ```bash
    sudo docker run -d -p 8080:8080 -v /opt/open-webui/data:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main
    ```

4.  **Troubleshooting - "Container name in use":** If the `setup_home_openwebui.sh` script was run previously, an empty container might already exist. If you see this error, simply stop and remove the old container, then re-run the `docker run` command above.
    ```bash
    # Run these two commands if you get the "Conflict" error
    sudo docker stop open-webui
    sudo docker rm open-webui
    ```

5.  **Verify It's Running:** Check that the container has started successfully and is in the "Up" state.
    ```bash
    sudo docker ps
    ```

---

## 3. Final Verification

The migration is now complete. The Vultr reverse proxy, when pointed to `192.168.2.60`, will now serve the Open WebUI application from your home lab with all of its original data and chat history intact.
