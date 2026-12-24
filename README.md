<p align="center">
  <img src="assets/lockup-sobre-oscuro.png" alt="ONOMARK" width="420">
</p>

<p align="center"><strong>EVERY NAME, EXAMINED CLOSELY</strong></p>

# ONOMARK API

One API for the checks that naming, onboarding, invoicing and compliance flows do by hand today:

- **Trademark answers for the United States and Canada.** Send a name, get back a verdict (`conflict`, `high_risk`, `review` or `clear`), the matching live trademarks (up to 10) and a plain-language explanation of why each match is a risk. **Answers per query, never raw register data.**
- **Register data for the UK, Colombia and Peru.** A UK company lookup with register data, persons with significant control and live officers; Colombian public tenders by keyword, category and region; and a check of any name or tax ID against Peru's five debarment lists. **Answers per query, never raw database dumps.**
- **European validations.** EU VAT numbers with company name, address and — when you pass your own VAT as requester — the official consultation number. Plus IBAN structure checks, email format and mail-server checks, and an SME combined check that runs them together in one call.

Every response carries the same envelope: `data`, `credits_charged`, `balance_after` and `latency_ms`. If a check cannot be completed, the call fails with `502` and the charge is **fully refunded** — you never pay for an answer you did not get.

## Get started in 2 minutes

1. Create a free developer account in the [developer panel](https://onomark.com/developers/panel/) — it comes with **25 free credits, valid 15 days, no card required**.
2. Create an API key (keys look like `onmk_…` and are shown once).
3. Make your first call:

```bash
curl -X POST https://nqnqpbusjrsartwjfznu.supabase.co/functions/v1/onomark-gateway/v1/validate/vat \
  -H "x-api-key: onmk_YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{ "country_code": "IE", "vat_number": "6388047V" }'
```

```json
{
  "data": {
    "valid": true,
    "country_code": "IE",
    "vat_number": "6388047V",
    "company_name": "GOOGLE IRELAND LIMITED",
    "company_address": "…",
    "consultation_number": null,
    "checked_at": "2026-12-24T00:00:00.000Z"
  },
  "credits_charged": 1,
  "balance_after": 24,
  "latency_ms": 812
}
```

Trademark search:

```bash
curl -X POST https://nqnqpbusjrsartwjfznu.supabase.co/functions/v1/onomark-gateway/v1/trademarks/search \
  -H "x-api-key: onmk_YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{ "name": "nike", "countries": ["US", "CA"], "limit": 10 }'
```

```json
{
  "data": {
    "query": "nike",
    "countries": ["US", "CA"],
    "verdict": "conflict",
    "matches": [
      { "country": "US", "denominacion": "NIKE", "titular": "Nike, Inc.",
        "clases": [25], "estado_registro": "Registered", "similitud": 1.0 }
    ],
    "explanation": "An identical live trademark was found. Using this name carries a direct conflict risk.",
    "total_matches": 8,
    "truncated": true
  },
  "credits_charged": 100,
  "balance_after": 900,
  "latency_ms": 1430
}
```

*(Match objects use the register's field names: `denominacion` = the mark as registered, `titular` = owner, `clases` = Nice classes, `estado_registro` = register status, `similitud` = similarity score 0–1.)*

## Endpoints

All endpoints are `POST` with a JSON body and the header `x-api-key: onmk_…`.

| Endpoint | Cost | What it returns |
|---|---|---|
| `POST /v1/validate/vat` | 1 credit | EU VAT validity, company name and address, consultation number when a requester is provided |
| `POST /v1/validate/iban` | 1 credit | IBAN structure (ISO 13616), mod-97 check digits, country, SEPA zone |
| `POST /v1/validate/email` | 1 credit | Address format and mail-server (MX) check. Mailbox existence is never claimed |
| `POST /v1/bundle/sme` | 20 credits | VAT with consultation number + IBAN + email + company data, in one call |
| `POST /v1/trademarks/search` | 100 → 50 credits | US & Canada trademark verdict, up to 10 matches and a risk explanation |
| `POST /v1/companies/uk-lookup` | 50 credits | UK company by exact number or name: status, address, SIC activities, previous names, persons with significant control, and officers added live from the register. Dissolved companies are not in the open snapshot — they return `found: false` with close matches |
| `POST /v1/procurement/co-tenders` | 20 credits | Colombian public tenders by keyword, category group and/or department, most recent first, up to 20 per call. The source publishes with a lag of about 4 days; every answer states its `data_as_of` date |
| `POST /v1/compliance/pe-sanctions` | 20 credits | A name or tax ID (RUC/DNI) checked against Peru's five official debarment lists: verdict `match`, `possible_match` or `no_match`, with the lists, record counts and cut-off dates stated in every answer |
| `POST /v1/trademarks/logo-check` | 200 credits | US & EU name + logo check: the name search plus each match's registered logo, an estimated visual similarity against your logo and the text read inside both logos. Only markets with a verified official logo source are accepted (today US & EU); any other market returns `market_not_covered` before charging |

Full contract: [`openapi.yaml`](openapi.yaml). Runnable examples: [`examples/`](examples/).

## Pricing

Credits are a wallet, not a subscription — and **paid credits never expire**.

| Pack | Price | Per simple validation |
|---|---|---|
| Free trial | 25 credits, valid 15 days, no card | — |
| 1,000 credits | €10 | €0.01 |
| 6,250 credits | €50 | €0.008 |
| 33,000 credits | €200 | ≈ €0.006 |

- Simple validations (VAT, IBAN, email): **1 credit** each. SME combined check: **20 credits** (€0.20 at the starter pack).
- Trademark searches are priced by your monthly volume: **100 credits** for the first 500 calls in a month, **75** up to 2,000, then **50** — roughly €1.00 down to €0.30 per check at pack prices, inside the US$0.50–2.00 band at every main tier.
- Register data: UK company lookup **50 credits**, Colombian tenders **20 credits**, Peru sanctions check **20 credits** — flat per query. A UK name search that needs the close-match pass can take up to ~90 seconds; if a data call cannot be completed, it is fully refunded like everything else.
- The logo check is **200 credits** flat (the name search is included): roughly €2.00 down to €1.21 per call at pack prices. It is the slowest call in the catalogue — allow up to ~2 minutes — and it is fully refunded if it cannot be completed.
- Optional automatic top-up: your wallet refills itself with the pack size you choose when the balance runs low. Change the size or switch it off any time.

Details: [onomark.com/developers/pricing](https://onomark.com/developers/pricing/)

## Errors

| Status | Meaning |
|---|---|
| `400` | Bad input (missing fields, name under 2 characters). Never charged |
| `401` | Missing or invalid API key |
| `402` | Insufficient credit balance |
| `403` | API key revoked |
| `429` | Per-key rate limit reached (response includes `limit_per_min`) |
| `502` | The check could not be completed — charge fully refunded |

## Terms that protect the data

The API sells **answers per query, never the underlying database**. Rate limits apply per key and bulk extraction is prohibited. Trademark results are capped at 10 matches per call and sorted by similarity.

## Prefer a human-readable report?

The same checks are available as finished, explained PDF reports on [onomark.com](https://onomark.com/) — US and EU trademark checks, an Amazon seller check with side-by-side comparisons, username checks across 15 social networks, verified business names and slogans, and more, in 8 languages.

## Links

- Developer panel: https://onomark.com/developers/panel/
- API home: https://onomark.com/developers/
- Trademark API: https://onomark.com/developers/trademark-api/
- VAT validation API: https://onomark.com/developers/vat-validation-api/
- Terms: https://onomark.com/terms/ · Privacy: https://onomark.com/privacy/
- Contact: support@onomark.com

<p align="center">
  <img src="assets/isotipo-color.png" alt="ONOMARK monocle" width="72"><br>
  © 2026 ONOMARK · onomark.com
</p>
