---
name: weather-report
description: Report current temperature, wind speed, and humidity for a location using Open-Meteo.
version: 1.1.0
metadata:
  hermes:
    tags: [weather, api]
    category: custom
---

# weather-report

## Steps
1. Get the latitude and longitude. If the user gives a city name, ask for coordinates or use a city you know the coordinates for, and say which you used.
2. Run exactly once: `bash ~/.hermes/skills/custom/weather-report/fetch_weather.sh LAT LON`
3. Read the "current" and "current_units" fields from the output.
4. Reply in 3 lines: temperature, wind speed, humidity, each with its unit.
5. If the request fails or a field is missing, report the failure. Do not invent values.
