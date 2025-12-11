#!/bin/bash

# System Status Dashboard Generator for 9River Home Lab
# This script checks the status of all system nodes and generates an HTML dashboard

OUTPUT_FILE="/var/www/html/status.html"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Function to check ping
check_ping() {
    local host=$1
    if ping -c 1 -W 2 "$host" &>/dev/null; then
        echo "✅ Online"
    else
        echo "❌ Offline"
    fi
}

# Function to check service
check_service() {
    local host=$1
    local port=$2
    local service=$3
    if timeout 5 bash -c "echo > /dev/tcp/$host/$port" 2>/dev/null; then
        echo "✅ Running"
    else
        echo "❌ Down"
    fi
}

# Function to check local service status
check_local_service() {
    local service=$1
    if sudo systemctl is-active --quiet "$service"; then
        echo "✅ Active"
    else
        echo "❌ Inactive"
    fi
}

# Generate HTML
cat > "$OUTPUT_FILE" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>9River Home Lab Status Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        h1 { color: #333; text-align: center; }
        .timestamp { text-align: center; color: #666; margin-bottom: 30px; }
        .node { background: white; border-radius: 8px; padding: 20px; margin: 10px 0; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .node h2 { margin-top: 0; color: #2c3e50; border-bottom: 2px solid #3498db; padding-bottom: 10px; }
        .status { display: flex; flex-wrap: wrap; gap: 15px; }
        .status-item { background: #f8f9fa; padding: 8px 12px; border-radius: 4px; border-left: 4px solid #3498db; }
        .status-item.good { border-left-color: #27ae60; }
        .status-item.bad { border-left-color: #e74c3c; }
        .legend { text-align: center; margin: 20px 0; font-size: 0.9em; color: #666; }
    </style>
</head>
<body>
    <div class="container">
        <h1>9River Home Lab Status Dashboard</h1>
        <div class="timestamp">Last updated: $TIMESTAMP</div>

        <div class="node">
            <h2>🌐 Vultr Proxy Node (proxy-sea1)</h2>
            <div class="status">
                <div class="status-item $(check_local_service nginx | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Nginx:</strong> $(check_local_service nginx)
                </div>
                <div class="status-item $(sudo wg show &>/dev/null && echo 'good' || echo 'bad')">
                    <strong>WireGuard:</strong> $(sudo wg show &>/dev/null && echo '✅ Connected' || echo '❌ Disconnected')
                </div>
                <div class="status-item good">
                    <strong>System Load:</strong> $(uptime | awk -F'load average:' '{ print $2 }' | xargs)
                </div>
                <div class="status-item good">
                    <strong>Disk Usage:</strong> $(df / | tail -1 | awk '{print $5}')
                </div>
            </div>
        </div>

        <div class="node">
            <h2>🖥️ Proxmox Hypervisor (192.168.2.45)</h2>
            <div class="status">
                <div class="status-item $(check_ping 192.168.2.45 | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Connectivity:</strong> $(check_ping 192.168.2.45)
                </div>
                <div class="status-item $(check_service 192.168.2.45 8006 proxmox | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Web Interface:</strong> $(check_service 192.168.2.45 8006 proxmox)
                </div>
            </div>
        </div>

        <div class="node">
            <h2>🤖 Open WebUI VM (bwopenwebui - 192.168.2.60)</h2>
            <div class="status">
                <div class="status-item $(check_ping 192.168.2.60 | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Connectivity:</strong> $(check_ping 192.168.2.60)
                </div>
                <div class="status-item $(check_service 192.168.2.60 8080 openwebui | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Open WebUI:</strong> $(check_service 192.168.2.60 8080 openwebui)
                </div>
                <div class="status-item $(check_service 192.168.2.60 11434 ollama | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Ollama API:</strong> $(check_service 192.168.2.60 11434 ollama)
                </div>
            </div>
        </div>

        <div class="node">
            <h2>🎮 2048 Game VM (BW2048 - 192.168.2.63)</h2>
            <div class="status">
                <div class="status-item $(check_ping 192.168.2.63 | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Connectivity:</strong> $(check_ping 192.168.2.63)
                </div>
                <div class="status-item $(check_service 192.168.2.63 80 nginx | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Web Service:</strong> $(check_service 192.168.2.63 80 nginx)
                </div>
            </div>
        </div>

        <div class="node">
            <h2>🎬 Emby Server (192.168.2.50:8096)</h2>
            <div class="status">
                <div class="status-item $(check_ping 192.168.2.50 | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Connectivity:</strong> $(check_ping 192.168.2.50)
                </div>
                <div class="status-item $(check_service 192.168.2.50 8096 emby | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Emby Service:</strong> $(check_service 192.168.2.50 8096 emby)
                </div>
            </div>
        </div>

        <div class="node">
            <h2>🎨 InvokeAI Server (192.168.2.50:9090)</h2>
            <div class="status">
                <div class="status-item $(check_ping 192.168.2.50 | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>Connectivity:</strong> $(check_ping 192.168.2.50)
                </div>
                <div class="status-item $(check_service 192.168.2.50 9090 invokeai | grep -q '✅' && echo 'good' || echo 'bad')">
                    <strong>InvokeAI Service:</strong> $(check_service 192.168.2.50 9090 invokeai)
                </div>
            </div>
        </div>

        <div class="legend">
            <p><strong>Legend:</strong> ✅ Good Status | ❌ Issue Detected | Dashboard refreshes every 5 minutes</p>
        </div>
    </div>
</body>
</html>
EOF

echo "Status dashboard generated at $OUTPUT_FILE"