#!/bin/bash

# This script fetches exchange rates for Waybar module.
# Dependencies: curl, jq, grep (with PCRE support, default on Linux), sed, bc

# --- Fetch BCV rate from bcv.org.ve ---
BCV_RATE=$(curl -sk https://www.bcv.org.ve | grep -o2P '(?<=centrado"><strong>\s)(.*)(?=\s\<\/strong>)' | tail -n 1 | awk '{printf "%.2f\n", $1}')

# --- Fetch Binance P2P rate (USDT/VES) ---
# Replicates the POST request with specific headers and JSON payload from the Rust code.
BINANCE_RATE=$(curl -sX POST -H "Accept: */*" -H "Accept-Encoding: gzip, deflate, br" -H "Accept-Language: en-GB,en-US;q=0.9,en;q=0.8" -H "Cache-Control: no-cache" -H "Connection: keep-alive" -H "Content-Type: application/json" -H "Host: p2p.binance.com" -H "Origin: https://p2p.binance.com" -H "Pragma: no-cache" -H "TE: Trailers" -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:88.0) Gecko/20100101 Firefox/88.0" -d '{ "asset": "USDT", "fiat": "VES", "merchantCheck": false, "page": 1, "payTypes": ["PagoMovil"], "publisherType": null, "rows": 1, "tradeType": "SELL" }' "https://p2p.binance.com/bapi/c2c/v2/friendly/c2c/adv/search" | gzip -d | jq '."data"[0]."adv"."price"|tonumber' | awk '{printf "%.2f\n", $1}')

# --- Fetch CoinMarketCap (Satoshi) rate ---
parent_path=$(
  cd "$(dirname "${BASH_SOURCE[0]}")" || exit
  pwd -P
)
source "$parent_path/.env"
USD_PER_SAT=$(curl -sH "X-CMC_PRO_API_KEY: ${API_KEY}" -H "Accept: application/json" "https://pro-api.coinmarketcap.com/v2/cryptocurrency/quotes/latest?id=1" | jq '.data."1".quote.USD.price' | awk '{printf "%.2f\n", 100000000/$1}')

# --- Format output for Waybar ---
TEXT_OUTPUT="🇻🇪 ${BCV_RATE}  🪙 ${BINANCE_RATE}  ⚡ ${USD_PER_SAT}"
TOOLTIP_OUTPUT="BCV (USD/VES): ${BCV_RATE}\nBinance P2P (USDT/VES SELL) ${BINANCE_RATE}\nSatoshi (SAT/USD): ${USD_PER_SAT}"

# Output as JSON for Waybar
cat <<EOF
{"text": "${TEXT_OUTPUT}","tooltip":"${TOOLTIP_OUTPUT}","class":"currency-rates"}
EOF
