#!/bin/sh
# Resolve this machine's location for WeatherService.
# Prints one JSON object: {"status":"success","lat":…,"lon":…,"city":"…","source":"…"}
# or {"status":"fail"}.
#
# GeoClue first, ip-api.com as the fallback. GeoClue refuses clients unless an
# agent is registered, and no-DE sessions (niri/Hyprland) don't start one, so the
# demo agent is launched here on first use and left running.

AGENT=/usr/lib/geoclue-2.0/demos/agent
WHEREAMI=/usr/lib/geoclue-2.0/demos/where-am-i
UA="quickshell-weather/1.0"

geoclue() {
    [ -x "$WHEREAMI" ] || return 1
    if ! pgrep -f "$AGENT" >/dev/null 2>&1; then
        setsid "$AGENT" >/dev/null 2>&1 </dev/null &
        sleep 1
    fi
    out=$("$WHEREAMI" -t 10 2>/dev/null)
    lat=$(printf '%s\n' "$out" | sed -n 's/^Latitude:[[:space:]]*\([-0-9.]*\).*/\1/p' | tail -n1)
    lon=$(printf '%s\n' "$out" | sed -n 's/^Longitude:[[:space:]]*\([-0-9.]*\).*/\1/p' | tail -n1)
    [ -n "$lat" ] && [ -n "$lon" ] || return 1

    # GeoClue has no place names; Nominatim's reverse lookup fills the city in.
    city=$(curl -sfS -m 8 -A "$UA" \
        "https://nominatim.openstreetmap.org/reverse?format=jsonv2&zoom=10&accept-language=en&lat=$lat&lon=$lon" \
        | jq -r '.address | (.city // .town // .village // .municipality // "")' 2>/dev/null)

    jq -cn --argjson lat "$lat" --argjson lon "$lon" --arg city "$city" \
        '{status:"success", lat:$lat, lon:$lon, city:$city, source:"geoclue"}'
}

geoclue && exit 0

# ip-api.com's free tier is HTTP-only.
curl -sfS -m 8 'http://ip-api.com/json/?fields=status,city,lat,lon' \
    | jq -c '. + {source:"ip-api"}' 2>/dev/null \
    || echo '{"status":"fail"}'
