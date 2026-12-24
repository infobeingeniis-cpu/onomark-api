#!/usr/bin/env bash
# ONOMARK API — curl examples
# Get a free key (25 trial credits, no card) at https://onomark.com/developers/panel/
# Usage: ONOMARK_API_KEY=onmk_... ./curl-examples.sh

set -euo pipefail
BASE="https://nqnqpbusjrsartwjfznu.supabase.co/functions/v1/onomark-gateway"
KEY="${ONOMARK_API_KEY:?Set ONOMARK_API_KEY first (keys start with onmk_)}"

echo "== VAT validation (1 credit) =="
curl -s -X POST "$BASE/v1/validate/vat" \
  -H "x-api-key: $KEY" \
  -H "Content-Type: application/json" \
  -d '{ "country_code": "IE", "vat_number": "6388047V" }'
echo

# Optional: to also receive the official consultation number, pass YOUR OWN
# real, valid VAT as the requester — the official service validates the
# requester too and rejects the whole check if it is not a real VAT number.
# There is no sample requester VAT: uncomment and fill in your own.
# curl -s -X POST "$BASE/v1/validate/vat" \
#   -H "x-api-key: $KEY" \
#   -H "Content-Type: application/json" \
#   -d '{ "country_code": "IE", "vat_number": "6388047V",
#         "requester_country_code": "ES", "requester_vat_number": "<your own VAT number>" }'

echo "== IBAN validation (1 credit) =="
curl -s -X POST "$BASE/v1/validate/iban" \
  -H "x-api-key: $KEY" \
  -H "Content-Type: application/json" \
  -d '{ "iban": "DE89 3704 0044 0532 0130 00" }'
echo

echo "== Email check (1 credit) =="
curl -s -X POST "$BASE/v1/validate/email" \
  -H "x-api-key: $KEY" \
  -H "Content-Type: application/json" \
  -d '{ "email": "billing@example.com" }'
echo

echo "== SME combined check (20 credits) =="
curl -s -X POST "$BASE/v1/bundle/sme" \
  -H "x-api-key: $KEY" \
  -H "Content-Type: application/json" \
  -d '{ "vat": { "country_code": "IE", "vat_number": "6388047V" },
        "iban": "DE89 3704 0044 0532 0130 00",
        "email": "billing@example.com" }'
echo

echo "== Trademark search, US & Canada (100 credits at the first volume tier) =="
curl -s -X POST "$BASE/v1/trademarks/search" \
  -H "x-api-key: $KEY" \
  -H "Content-Type: application/json" \
  -d '{ "name": "velora", "countries": ["US", "CA"], "limit": 10 }'
echo
