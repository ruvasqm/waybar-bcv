#!/bin/bash
# --- Fetch CoinMarketCap (Satoshi) rate ---
parent_path=$(
  cd "$(dirname "${BASH_SOURCE[0]}")" || exit
  pwd -P
)
source "$parent_path/.env"

TEXT_OUTPUT=$(curl -sH "X-CMC_PRO_API_KEY: ${API_KEY}" -H "Accept: application/json" "https://pro-api.coinmarketcap.com/v2/cryptocurrency/quotes/latest?id=1" | jq '.data."1".quote.USD.price' | awk '{printf "%.2f\n", 100000000/$1}')

# Output as JSON for Waybar
cat <<EOF
{"text": "${TEXT_OUTPUT}","class":"satoshi-rate"}
EOF
