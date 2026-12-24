// ONOMARK API — JavaScript examples (Node 18+ / modern browsers, fetch built in).
// Get a free key (25 trial credits, no card) at https://onomark.com/developers/panel/
//   ONOMARK_API_KEY=onmk_... node javascript_example.js

const BASE = "https://nqnqpbusjrsartwjfznu.supabase.co/functions/v1/onomark-gateway";
const KEY = process.env.ONOMARK_API_KEY; // keys start with onmk_

async function call(path, payload) {
  const res = await fetch(BASE + path, {
    method: "POST",
    headers: { "x-api-key": KEY, "Content-Type": "application/json" },
    body: JSON.stringify(payload),
  });
  const body = await res.json();
  if (!res.ok) {
    // 400 bad input (never charged) · 401 bad key · 402 no balance
    // 403 revoked key · 429 rate limited · 502 check failed, fully refunded
    throw new Error(`${res.status}: ${JSON.stringify(body)}`);
  }
  return body;
}

// VAT validation — 1 credit
const vat = await call("/v1/validate/vat", { country_code: "IE", vat_number: "6388047V" });
console.log("VAT:", vat.data.valid, "→", vat.data.company_name, `(balance: ${vat.balance_after})`);

// IBAN validation — 1 credit
const iban = await call("/v1/validate/iban", { iban: "DE89 3704 0044 0532 0130 00" });
console.log("IBAN valid:", iban.data.valid, "| SEPA:", iban.data.sepa_zone);

// SME combined check — 20 credits: VAT + IBAN + email + company in one call
const sme = await call("/v1/bundle/sme", {
  vat: { country_code: "IE", vat_number: "6388047V" },
  iban: "DE89 3704 0044 0532 0130 00",
  email: "billing@example.com",
});
console.log("SME company:", sme.data.company?.name);

// Trademark search (US & Canada) — priced by monthly volume, 100 credits at tier 1
const tm = await call("/v1/trademarks/search", { name: "velora", countries: ["US", "CA"], limit: 10 });
console.log("Trademark verdict:", tm.data.verdict, "—", tm.data.explanation);
for (const m of tm.data.matches) {
  console.log(`  ${m.country}  ${m.denominacion}  owner: ${m.titular}  classes: ${m.clases}  similarity: ${m.similitud}`);
}
