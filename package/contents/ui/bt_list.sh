#!/usr/bin/env bash
export LC_ALL=C

python3 -c '
import subprocess, json

try:
    all_out = subprocess.check_output(["bluetoothctl", "devices"], stderr=subprocess.DEVNULL).decode("utf-8", errors="ignore")
    conn_out = subprocess.check_output(["bluetoothctl", "devices", "Connected"], stderr=subprocess.DEVNULL).decode("utf-8", errors="ignore")
except Exception:
    print("[]")
    raise SystemExit(0)

conn_macs = set()
for line in conn_out.splitlines():
    parts = line.split(" ", 2)
    if len(parts) >= 2 and parts[0] == "Device":
        conn_macs.add(parts[1])

devs = []
for line in all_out.splitlines():
    parts = line.split(" ", 2)
    if len(parts) >= 3 and parts[0] == "Device":
        mac = parts[1]
        name = parts[2].strip()
        devs.append({"mac": mac, "name": name, "connected": mac in conn_macs})

devs.sort(key=lambda x: (not x["connected"], x["name"]))
print(json.dumps(devs[:20]))
'
