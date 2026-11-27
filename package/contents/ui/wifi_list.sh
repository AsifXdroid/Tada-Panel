#!/usr/bin/env bash
export LC_ALL=C

python3 -c '
import subprocess, json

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
    if ssid not in seen or active or sig > seen[ssid]["signal"]:
        seen[ssid] = {"active": active, "ssid": ssid, "signal": sig, "sec": sec}

nets = sorted(seen.values(), key=lambda x: (not x["active"], -x["signal"], x["ssid"]))
print(json.dumps(nets[:20]))
'
