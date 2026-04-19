import requests, json, sys, os

def get_soc_ip():
    config_path = os.path.join(os.path.dirname(__file__), '..', 'config.conf')
    try:
        with open(config_path, "r") as f:
            for line in f:
                if line.startswith("SOC_IP="):
                    return line.split("=")[1].strip()
    except Exception:
        pass
    return None

soc_ip = get_soc_ip()

with open(sys.argv[1]) as f:
    data = json.load(f)

# Print for local visibility
print(json.dumps(data, indent=2))

if soc_ip:
    url = f"http://{soc_ip}/api/alerts"
    print(f"[*] Sending alert to {url}...")
    try:
        # Uncomment below to actually send to the SOC
        # response = requests.post(url, json=data, timeout=5)
        # print(f"[+] Server responded: {response.status_code}")
        pass
    except Exception as e:
        print(f"[!] Failed to send alert to {url}: {e}")
else:
    print("[!] No SOC_IP found in config.conf. Alert not sent.")

