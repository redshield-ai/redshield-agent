# /// script
# dependencies = [
#   "requests",
# ]
# ///

import requests, json, sys, os

def get_soc_ip():
    config_path = os.path.join(os.path.dirname(__file__), '..', 'config.conf')
    soc_ip_from_config = None
    config_lines = []
    
    # Try to read config.conf
    try:
        with open(config_path, "r") as f:
            config_lines = f.readlines()
            for line in config_lines:
                if line.startswith("SOC_IP="):
                    soc_ip_from_config = line.split("=")[1].strip()
                    break
    except FileNotFoundError:
        # If config.conf doesn't exist, it will be created later if an IP is provided
        pass
    except Exception as e:
        print(f"[!] Error reading config.conf: {e}")

    if soc_ip_from_config and soc_ip_from_config != "EXTERNAL_URL_PLACEHOLDER":
        return soc_ip_from_config
    else:
        print("[!] SOC_IP not found or is a placeholder in config.conf.")
        user_input_soc_ip = input("Please enter the SOC IP address (e.g., 127.0.0.1) to save: ").strip()
        if user_input_soc_ip:
            # Write the user-provided IP back to config.conf
            new_config_lines = []
            ip_found_in_file = False
            for line in config_lines:
                if line.startswith("SOC_IP="):
                    new_config_lines.append(f"SOC_IP={user_input_soc_ip}\n")
                    ip_found_in_file = True
                else:
                    new_config_lines.append(line)
            
            if not ip_found_in_file:
                new_config_lines.append(f"SOC_IP={user_input_soc_ip}\n")
            
            try:
                with open(config_path, "w") as f:
                    f.writelines(new_config_lines)
                print(f"[+] SOC IP '{user_input_soc_ip}' saved to {config_path}")
            except Exception as e:
                print(f"[!] Error saving SOC IP to config.conf: {e}")
            
            return user_input_soc_ip
        else:
            print("[!] No SOC IP provided by user. Alert will not be sent.")
            return None

soc_ip = get_soc_ip()


with open(sys.argv[1]) as f:
    data = json.load(f)

# Print for local visibility
print(json.dumps(data, indent=2))

if soc_ip:
    url = f"http://{soc_ip}:8000/api/alerts"
    print(f"[*] Sending alert to {url}...")
    try:
        # Uncomment below to actually send to the SOC
        response = requests.post(url, json=data, timeout=5)
        print(f"[+] Server responded: {response.status_code}")
        pass
    except Exception as e:
        print(f"[!] Failed to send alert to {url}: {e}")
else:
    print("[!] No SOC_IP found in config.conf. Alert not sent.")

