#!/usr/bin/env bash
# Usage: fetch_weather.sh LAT LON
# Fetches current weather from Open-Meteo (no API key) and prints the JSON.
set -euo pipefail

LAT="${1:?usage: fetch_weather.sh LAT LON}"
LON="${2:?usage: fetch_weather.sh LAT LON}"
OUT_DIR="/kaggle/working/notes"
OUT_FILE="$OUT_DIR/weather-$LAT-$LON.json"

mkdir -p "$OUT_DIR"
curl -s -m 20 "https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=temperature_2m,wind_speed_10m,relative_humidity_2m" -o "$OUT_FILE"
cat "$OUT_FILE"
