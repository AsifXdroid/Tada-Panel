#!/usr/bin/env bash
export LC_ALL=C

# CPU % via /proc/stat delta (no sleep!)
read -r _ u2 n2 s2 i2 w2 q2 sq2 _ < /proc/stat
idle2=$((i2 + w2))
tot2=$((u2 + n2 + s2 + idle2 + q2 + sq2))

cpu=0
prev_file="/tmp/ryoku_cc_cpu_prev"
if [ -r "$prev_file" ]; then
    read -r tot1 idle1 < "$prev_file"
    dt=$((tot2 - tot1))
    di=$((idle2 - idle1))
    if [ "$dt" -gt 0 ]; then
        cpu=$(( (100 * (dt - di)) / dt ))
        [ "$cpu" -lt 0 ] && cpu=0
        [ "$cpu" -gt 100 ] && cpu=100
    fi
fi
printf '%s %s\n' "$tot2" "$idle2" > "$prev_file"

# CPU GHz
cpu_ghz="0.00"
if [ -r /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq ]; then
    khz=$(< /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
    cpu_ghz=$(awk "BEGIN {printf \"%.2f\", $khz / 1000000}")
fi

# CPU Temp
cpu_temp=0
for tz in /sys/class/thermal/thermal_zone*/temp; do
    if [ -r "$tz" ]; then
        t=$(< "$tz")
        if [ -n "$t" ] && [ "$t" -gt 1000 ]; then
            t_c=$((t / 1000))
            if [ "$t_c" -gt "$cpu_temp" ] && [ "$t_c" -lt 125 ]; then
                cpu_temp=$t_c
            fi
        fi
    fi
done

# Uptime & Load
read -r up_s _ < /proc/uptime
up_s=${up_s%.*}
read -r load1 _ < /proc/loadavg

# Memory
mem_total_kb=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
mem_avail_kb=$(awk '/MemAvailable:/ {print $2}' /proc/meminfo)
mem_used_kb=$((mem_total_kb - mem_avail_kb))
mem_pct=$(( (100 * mem_used_kb) / mem_total_kb ))
mem_used_gb=$(awk "BEGIN {printf \"%.1f\", $mem_used_kb / 1048576}")
mem_total_gb=$(awk "BEGIN {printf \"%.1f\", $mem_total_kb / 1048576}")

# Battery
bat_pct=100
bat_status="AC"
for b in /sys/class/power_supply/BAT*; do
    if [ -r "$b/capacity" ]; then
        bat_pct=$(< "$b/capacity")
        bat_status=$(< "$b/status")
        break
    fi
done

# Volume (PipeWire wpctl)
vol=100
vol_mute=0
wp_out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
if [ -n "$wp_out" ]; then
    vol=$(echo "$wp_out" | awk '{printf "%d", $2 * 100}')
    [[ "$wp_out" == *MUTED* ]] && vol_mute=1
fi

# Brightness (direct sysfs read for speed, fallback to brightnessctl)
bri=100
bl_found=0
for bl in /sys/class/backlight/*; do
    if [ -r "$bl/brightness" ] && [ -r "$bl/max_brightness" ]; then
        b_cur=$(< "$bl/brightness")
        b_max=$(< "$bl/max_brightness")
        if [ "$b_max" -gt 0 ]; then
            bri=$(( (100 * b_cur + b_max / 2) / b_max ))
            bl_found=1
        fi
        break
    fi
done
if [ "$bl_found" -eq 0 ] && command -v brightnessctl >/dev/null 2>&1; then
    bri=$(brightnessctl -m 2>/dev/null | cut -d',' -f4 | tr -d '%')
    [ -z "$bri" ] && bri=100
fi

# Wi-Fi
wifi_radio="0"
wifi_ssid=""
wifi_sig=0
if command -v nmcli >/dev/null 2>&1; then
    [ "$(nmcli radio wifi 2>/dev/null)" = "enabled" ] && wifi_radio="1"
    wifi_line=$(nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi 2>/dev/null | grep '^yes:' | head -n 1)
    if [ -n "$wifi_line" ]; then
        wifi_ssid=$(echo "$wifi_line" | cut -d':' -f2)
        wifi_sig=$(echo "$wifi_line" | cut -d':' -f3)
    fi
fi

# Bluetooth
bt_on="0"
bt_dev=""
if command -v bluetoothctl >/dev/null 2>&1; then
    bt_show=$(bluetoothctl show 2>/dev/null)
    [[ "$bt_show" == *"Powered: yes"* ]] && bt_on="1"
    if [ "$bt_on" = "1" ]; then
        bt_dev=$(bluetoothctl devices Connected 2>/dev/null | head -n 1 | cut -d' ' -f3-)
    fi
fi

# Night Light
night="false"
if command -v qdbus6 >/dev/null 2>&1; then
    nl_active=$(qdbus6 org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight.running 2>/dev/null || echo "false")
    nl_enabled=$(qdbus6 org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight.enabled 2>/dev/null || echo "false")
    if [ "$nl_active" = "true" ] || [ "$nl_enabled" = "true" ]; then
        night="true"
    fi
fi
if [ "$night" = "false" ] && [ -r "$HOME/.config/kwinrc" ]; then
    nl_val=$(kreadconfig6 --file kwinrc --group NightColor --key Active 2>/dev/null)
    [ "$nl_val" = "true" ] && night="true"
fi

# Caffeine
caffeine="false"
pgrep -f "ryoku_caffeine_inhibit" >/dev/null 2>&1 && caffeine="true"

# Do Not Disturb
dnd="false"
if command -v qdbus6 >/dev/null 2>&1; then
    dnd_val=$(qdbus6 org.kde.plasmashell /org/freedesktop/Notifications org.freedesktop.DBus.Properties.Get org.freedesktop.Notifications Inhibited 2>/dev/null || echo "false")
    [ "$dnd_val" = "true" ] && dnd="true"
fi

# Power Profile
power_profile="balanced"
if command -v powerprofilesctl >/dev/null 2>&1; then
    power_profile=$(powerprofilesctl get 2>/dev/null || echo "balanced")
fi

# Battery Charging
bat_charging="0"
[[ "$bat_status" == *"Charging"* ]] && bat_charging="1"

# Media (playerctl)
media_title=""
media_artist=""
media_status="Stopped"
media_art=""
if command -v playerctl >/dev/null 2>&1; then
    media_status=$(playerctl status 2>/dev/null || echo "Stopped")
    if [ "$media_status" = "Playing" ] || [ "$media_status" = "Paused" ]; then
        media_title=$(playerctl metadata title 2>/dev/null | sed 's/\\/\\\\/g; s/"/\\"/g')
        media_artist=$(playerctl metadata artist 2>/dev/null | sed 's/\\/\\\\/g; s/"/\\"/g')
        media_art=$(playerctl metadata mpris:artUrl 2>/dev/null | sed 's/\\/\\\\/g; s/"/\\"/g')
    fi
fi

# Colors from ~/.cache/ryoku/colors.json
colors_json="{}"
if [ -r "$HOME/.cache/ryoku/colors.json" ]; then
    colors_json=$(tr -d '\n' < "$HOME/.cache/ryoku/colors.json")
fi

user_name="${USER:-$(whoami)}"
host_name=$(hostname 2>/dev/null || echo "arch")

printf '{"user":"%s","host":"%s","uptime":%s,"load":"%s","cpu":%s,"cpu_ghz":"%s","cpu_temp":%s,"mem_pct":%s,"mem_used":"%s","mem_total":"%s","bat_pct":%s,"bat_status":"%s","bat_charging":%s,"vol":%s,"vol_mute":%s,"bri":%s,"wifi_radio":"%s","wifi_ssid":"%s","wifi_sig":%s,"bt_on":"%s","bt_dev":"%s","night":"%s","caffeine":"%s","dnd":"%s","power_profile":"%s","media_title":"%s","media_artist":"%s","media_status":"%s","media_art":"%s","colors":%s}\n' \
  "$user_name" "$host_name" "$up_s" "$load1" "$cpu" "$cpu_ghz" "$cpu_temp" "$mem_pct" "$mem_used_gb" "$mem_total_gb" \
  "$bat_pct" "$bat_status" "$bat_charging" "$vol" "$vol_mute" "$bri" "$wifi_radio" "$wifi_ssid" "${wifi_sig:-0}" "$bt_on" "$bt_dev" \
  "$night" "$caffeine" "$dnd" "$power_profile" "$media_title" "$media_artist" "$media_status" "$media_art" "$colors_json"
