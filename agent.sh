#!/bin/bash

# Get the directory of the script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Ensure local bin is in PATH
export PATH="$HOME/.local/bin:$PATH"

# Check for uv and install if missing
if ! command -v uv &> /dev/null && [ ! -f "$HOME/.local/bin/uv" ]; then
    echo "[!] uv not found. Installing..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi

# Check for jq and install if missing
if ! command -v jq &> /dev/null; then
    echo "[!] jq not found. Installing..."
    if [ -f /usr/bin/apt ]; then
        sudo apt update && sudo apt install jq -y
    elif [ -f /usr/bin/yum ]; then
        sudo yum install jq -y
    else
        echo "[!] Package manager not supported. Please install jq manually."
        exit 1
    fi
fi

# Check for SOC IP in config.conf
if [ ! -f config.conf ] || ! grep -q "SOC_IP=" config.conf; then
    read -p "[?] Enter the SOC IP address for alerts: " SOC_IP
    echo "SOC_IP=$SOC_IP" >> config.conf
fi

# Ensure all scripts are executable
chmod +x core/*.sh engine/*.sh alerts/*.sh response/*.sh

echo "[+] RedShield Agent is starting..."

# Start the ingestion and pipeline
./core/ingest_syslog.sh | while read -r line; do
    ./core/parser.sh "$line"
done
