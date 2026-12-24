"""ONOMARK API — Python examples (standard library only).

Get a free key (25 trial credits, no card) at https://onomark.com/developers/panel/

    export ONOMARK_API_KEY=onmk_...
    python3 python_example.py
"""

import json
import os
import urllib.request

BASE = "https://nqnqpbusjrsartwjfznu.supabase.co/functions/v1/onomark-gateway"
KEY = os.environ["ONOMARK_API_KEY"]  # keys start with onmk_


def call(path: str, payload: dict) -> dict:
    req = urllib.request.Request(
        BASE + path,
        data=json.dumps(payload).encode(),
        method="POST",
        headers={"x-api-key": KEY, "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            return json.loads(resp.read())
    except urllib.error.HTTPError as e:
        # 400 bad input (never charged) · 401 bad key · 402 no balance
        # 403 revoked key · 429 rate limited · 502 check failed, fully refunded
        raise SystemExit(f"{e.code}: {e.read().decode('utf-8', 'replace')}")


# VAT validation — 1 credit
vat = call("/v1/validate/vat", {"country_code": "IE", "vat_number": "6388047V"})
print("VAT:", vat["data"]["valid"], "→", vat["data"]["company_name"],
      f"(balance: {vat['balance_after']})")

# IBAN validation — 1 credit
iban = call("/v1/validate/iban", {"iban": "DE89 3704 0044 0532 0130 00"})
print("IBAN valid:", iban["data"]["valid"], "| SEPA:", iban["data"]["sepa_zone"])

# SME combined check — 20 credits: VAT + IBAN + email + company in one call
sme = call("/v1/bundle/sme", {
    "vat": {"country_code": "IE", "vat_number": "6388047V"},
    "iban": "DE89 3704 0044 0532 0130 00",
    "email": "billing@example.com",
})
print("SME company:", (sme["data"]["company"] or {}).get("name"))

# Trademark search (US & Canada) — priced by monthly volume, 100 credits at tier 1
tm = call("/v1/trademarks/search", {"name": "velora", "countries": ["US", "CA"], "limit": 10})
print("Trademark verdict:", tm["data"]["verdict"], "—", tm["data"]["explanation"])
for m in tm["data"]["matches"]:
    print(f"  {m['country']}  {m['denominacion']}  owner: {m['titular']}  "
          f"classes: {m['clases']}  similarity: {m['similitud']}")
