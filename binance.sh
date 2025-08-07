#!/bin/bash
# --- Fetch Binance P2P rate (USDT/VES) ---
TEXT_OUTPUT=$(curl -sX POST -H "Accept: */*" -H "Accept-Encoding: gzip, deflate, br" -H "Accept-Language: en-GB,en-US;q=0.9,en;q=0.8" -H "Cache-Control: no-cache" -H "Connection: keep-alive" -H "Content-Type: application/json" -H "Host: p2p.binance.com" -H "Origin: https://p2p.binance.com" -H "Pragma: no-cache" -H "TE: Trailers" -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:88.0) Gecko/20100101 Firefox/88.0" -d '{ "asset": "USDT", "fiat": "VES", "merchantCheck": false, "page": 1, "payTypes": ["PagoMovil"], "publisherType": null, "rows": 1, "tradeType": "SELL" }' "https://p2p.binance.com/bapi/c2c/v2/friendly/c2c/adv/search" | gzip -d | jq '."data"[0]."adv"."price"|tonumber' | awk '{printf "%.2f\n", $1}')

# Output as JSON for Waybar
cat <<EOF
{"text": "${TEXT_OUTPUT}","class":"binance-rate"}
EOF
