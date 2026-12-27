<p align="center">
  <img src="assets/lockup-sobre-oscuro.png" alt="ONOMARK" width="420">
</p>

<p align="center"><strong>EVERY NAME, EXAMINED CLOSELY</strong></p>

# ONOMARK API

One API for two jobs that naming, onboarding and invoicing flows do by hand today:

- **Trademark answers for nine registers.** Send a name, get back a verdict (`conflict`, `high_risk`, `review` or `clear`), the matching trademarks (up to 10 per register) and a plain-language explanation of why each match is a risk. The United States and the European Union are queried live; Canada, Singapore, Brazil, Chile, Colombia, Peru and Ecuador are answered from ONOMARK's own register databases, and every response carries a per-country coverage note (live / complete / partial / degraded) — a register that cannot be verified never comes back as clear. **Answers per query, never raw register data.**
- **European validations.** EU VAT numbers with company name, address and — when you pass your own VAT as requester — the official consultation number. Plus IBAN structure checks, email format and mail-server checks, and an SME combined check that runs them together in one call.

Every response carries the same envelope: `data`, `credits_charged`, `balance_after`, `latency_ms` — and, since the delivery protocol, `usage_id`, `delivery_status` and a `delivery` block. If a check cannot be completed, the call fails with `502` and the charge is **fully refunded** — you never pay for an answer you did not get.

**No charged answer is ever lost.** The full result of every charged call is stored server-side under its `usage_id`. If a response is lost in transit, recover the very same result free of charge with `POST /v1/usage/recover`, confirm deliveries with `POST /v1/usage/confirm`, and list what is still pending with `POST /v1/usage/pending`. Results are kept for 7 days — you never pay twice for the same answer. The Python SDK (1.1.2, on PyPI) confirms and recovers automatically; the JavaScript SDK adds the same automatic confirmation and recovery in its 1.1.1 release. Raw HTTP clients can call the three endpoints directly.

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
| `POST /v1/trademarks/search` | 100 → 50 credits | Trademark verdict across nine registers (US, EU, CA, SG, BR, CL, CO, PE, EC), up to 10 matches per register, per-country coverage notes and a risk explanation |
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
- The logo check is **200 credits** flat (the name search is included): roughly €2.00 down to €1.21 per call at pack prices. It is delivered **asynchronously**: the call answers `202 Accepted` at once with a `usage_id` — most results are ready in about a minute, and under load it can take up to 15 minutes. Fetch the full result with `POST /v1/usage/recover` (free; `409 in_progress` while it runs) and confirm it with `POST /v1/usage/confirm`; it also appears in your panel. If the logo source cannot be verified, the result is still delivered — clearly marked `source_status: not_verified` with a warning, the matches listed and no logo comparison performed — and the charge stands. If it cannot be completed at all, the 200 credits are refunded in full automatically.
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
