# API conventions

- Prefix: `/api/v1`
- JSON over HTTPS; OpenAPI specification required before frontend integration.
- Use UUID identifiers and UTC timestamps.
- Monetary values are decimal strings in API payloads, accompanied by an explicit asset code; never JavaScript floating-point numbers.
- Require `Idempotency-Key` on state-changing financial requests.
- Return stable error codes, correlation IDs and safe user messages.
- Use cursor pagination for transaction and audit feeds.
- Never expose internal partner secrets, custody details or unnecessary KYC data to customer clients.
- Webhooks must be signature-verified, timestamp-checked, replay-protected and idempotently processed.

Illustrative balance response:

```json
{
  "accountId": "00000000-0000-0000-0000-000000000000",
  "assetCode": "USD",
  "ledgerBalance": "1000.00",
  "availableBalance": "900.00",
  "reservedBalance": "100.00",
  "asOf": "2026-12-28T12:00:00Z",
  "environment": "DEMO"
}
```
