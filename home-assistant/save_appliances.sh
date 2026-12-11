#!/bin/sh
# Saves the appliance list sent by the elkalk2 web app.
# Install as /config/save_appliances.sh on Home Assistant.
# Usage: sh /config/save_appliances.sh <base64-encoded JSON>
dir=/config/www/elkalk2
mkdir -p "$dir" || exit 1
printf '%s' "$1" | base64 -d > "$dir/appliances.json.tmp" || { rm -f "$dir/appliances.json.tmp"; exit 1; }
[ -s "$dir/appliances.json.tmp" ] || { rm -f "$dir/appliances.json.tmp"; exit 1; }
mv "$dir/appliances.json.tmp" "$dir/appliances.json"
