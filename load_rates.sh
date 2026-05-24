#!/usr/bin/env bash
set -euo pipefail
LOG=~/projects/sandbox/load.log
TS=$(date '+%F %T')

curl -s "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json" -o /tmp/rates.json
jq -r '.[] | [.cc,.rate,.exchangedate] | @csv' /tmp/rates.json > /tmp/rates.csv
ROWS=$(wc -l < /tmp/rates.csv)

docker exec -i pg-sandbox psql -U zbsk -d sandbox -c \
  "CREATE TABLE IF NOT EXISTS practice.rates_raw (cc text, rate numeric, dt text, loaded_at timestamptz DEFAULT now());"

cat /tmp/rates.csv | docker exec -i pg-sandbox psql -U zbsk -d sandbox -c \
  "\copy practice.rates_raw(cc,rate,dt) FROM STDIN CSV"

echo "$TS loaded $ROWS rows" >> "$LOG"
