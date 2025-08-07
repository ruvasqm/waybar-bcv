#!/bin/bash
# --- Fetch BCV rate from bcv.org.ve ---
TEXT_OUTPUT=$(curl -sk https://www.bcv.org.ve | grep -oP '(?<=centrado"><strong>\s)(.*)(?=\s\<\/strong>)' | tail -n 1 | awk '{printf "%.2f\n", $1}')

# Output as JSON for Waybar
cat <<EOF
{"text": "${TEXT_OUTPUT}","class":"bcv-rate"}
EOF
