#!/usr/bin/env bash
# Daily weather automation: fetch weather for each city, ask the local
# Hermes model for one line of clothing advice, and write one Markdown report.
set -uo pipefail

SKILL_DIR="$HOME/.hermes/skills/custom/weather-report"
NOTES="/kaggle/working/notes"
REPORT="$NOTES/daily-weather-$(date +%F).md"
MODEL_URL="http://127.0.0.1:8080/v1"

CITIES=("Berlin 52.52 13.41" "London 51.51 -0.13" "Tokyo 35.68 139.69")

mkdir -p "$NOTES"
echo "# Daily weather report $(date +%F)" > "$REPORT"

for entry in "${CITIES[@]}"; do
  read -r CITY LAT LON <<< "$entry"
  JSON=$(bash "$SKILL_DIR/fetch_weather.sh" "$LAT" "$LON" 2>/dev/null)
  if [ -z "$JSON" ]; then
    echo -e "\n## $CITY\nWeather fetch failed." >> "$REPORT"
    continue
  fi
  ADVICE=$(hermes chat -q "Weather data for $CITY: $JSON. Reply with one short sentence of clothing advice only." \
    --oneshot -Q --max-turns 1 --provider custom --base-url "$MODEL_URL" -m hermes-4-14b 2>/dev/null)
  printf "\n## %s\n%s\n\nAdvice: %s\n" "$CITY" "$JSON" "$ADVICE" >> "$REPORT"
done

echo "Report written to $REPORT"
