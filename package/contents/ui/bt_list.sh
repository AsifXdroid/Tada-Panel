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
        is_conn = mac in conn_macs

        glyph = "bluetooth"
        nl = name.lower()
        if any(k in nl for k in ["airdope", "buds", "headset", "ear", "headphone", "audio"]):
            glyph = "headphones"
        elif any(k in nl for k in ["aavante", "speaker", "soundbar"]):
            glyph = "speaker"
        elif any(k in nl for k in ["phone", "pro", "note", "galaxy", "iphone", "pixel"]):
            glyph = "smartphone"
        elif any(k in nl for k in ["mouse"]):
            glyph = "mouse"
        elif any(k in nl for k in ["keyboard"]):
            glyph = "keyboard"

        devs.append({"mac": mac, "name": name, "connected": is_conn, "glyph": glyph})

devs.sort(key=lambda x: (not x["connected"], x["name"]))
print(json.dumps(devs[:25]))
'
