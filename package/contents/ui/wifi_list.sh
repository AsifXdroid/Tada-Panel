#!/usr/bin/env bash
export LC_ALL=C

python3 -c '
import subprocess, json

# 1. Gather all saved Wi-Fi connection names from NetworkManager
try:
    conn_out = subprocess.check_output(["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"], stderr=subprocess.DEVNULL).decode("utf-8", errors="ignore")
    saved_wifi = set()
    for line in conn_out.splitlines():
        parts = line.split(":")
        if len(parts) >= 2 and any(k in parts[1] for k in ["wireless", "wifi", "802-11-wireless"]):
            saved_wifi.add(parts[0].strip())
except Exception:
    saved_wifi = set()

# 2. Gather currently visible Wi-Fi access points
try:
    out = subprocess.check_output(["nmcli", "-t", "-f", "ACTIVE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list"], stderr=subprocess.DEVNULL).decode("utf-8", errors="ignore")
except Exception:
    print("[]")
    raise SystemExit(0)

seen = {}
for line in out.splitlines():
    parts = line.split(":")
    if len(parts) < 4:
        continue
    active = (parts[0] == "yes")
    ssid = parts[1].strip()
    if not ssid:
        continue
    try:
        sig = int(parts[2])
    except Exception:
        sig = 0
    sec = parts[3].strip()
    is_saved = ssid in saved_wifi
    is_secured = (sec != "" and sec != "--")
    if ssid not in seen or active or sig > seen[ssid]["signal"]:
        seen[ssid] = {
            "active": active,
            "ssid": ssid,
            "signal": sig,
            "sec": sec,
            "saved": is_saved,
            "secured": is_secured
        }

nets = sorted(seen.values(), key=lambda x: (not x["active"], not x["saved"], -x["signal"], x["ssid"]))
print(json.dumps(nets[:25]))
'
