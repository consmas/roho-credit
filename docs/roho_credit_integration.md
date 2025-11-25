# Roho Credit Integration Guide (Laravel-friendly)

Base URL: `http://165.232.104.182`

## Authentication & Signatures
- `Authorization: Bearer <api_key>` (your merchant API key).
- `X-Roho-Signature`: Base64(HMAC-SHA256(secret=<api_key>, body=<raw JSON>)).
- `Content-Type: application/json`.
- In production, include signatures on every request; for GET with empty body, sign `""`.

## Endpoints
- `GET /api/institutions` — list active institutions.
- `POST /api/financing_applications` — create a financing application.
- `GET /api/financing_applications/:id` — fetch a financing application (same merchant).

## Request Payload (GHS inputs)
You can send Ghana cedi amounts directly using `amount_ghs` and `monthly_income_ghs`. The server converts to cents internally. If you prefer, you can still send `amount_cents` / `monthly_income_cents` as integers.

```json
{
  "financing_application": {
    "institution_id": 1,
    "external_order_id": "ORDER-123",
    "amount_ghs": 1250.00,
    "currency": "GHS",
    "customer_first_name": "Ama",
    "customer_last_name": "Mensah",
    "customer_email": "ama@example.com",
    "customer_phone": "+233500000000",
    "customer_date_of_birth": "1990-01-01",
    "customer_address": "12 High St",
    "customer_city": "Accra",
    "customer_country": "GH",
    "id_number": "GHA-12345",
    "employment_status": "employed",
    "employer_name": "Acme Ltd",
    "monthly_income_ghs": 8000.00,
    "consent_given": true,
    "metadata": { "cart_id": "CART-9" }
  }
}
```

**Response (201)**: `{ id, status, institution, order, customer, consented_at }` with `status` starting as `"pending"`.

## Hosted Checkout Popup
- URL: `http://165.232.104.182/checkout/popup`
- Uses server-side institution list and posts to `/api/financing_applications`.
- Requires `ROHO_MERCHANT_API_KEY` set on the server for authorization.
- You can prefill order details by passing query params, e.g. `http://165.232.104.182/checkout/popup?external_order_id=ORDER-123&amount_ghs=1250.00&currency=GHS` (aliases: `order_id` for `external_order_id`, `amount` for `amount_ghs`).

## Webhooks (merchant-facing)
- If the merchant configures `webhook_url`, events are POSTed with `X-Roho-Signature` signed using `webhook_signing_secret`.
- Verify by recomputing `Base64(HMAC-SHA256(secret=<webhook_signing_secret>, body=<raw_body>))`.

## Laravel Example (with signature)
```php
<?php
$payload = [
    "financing_application" => [
        "institution_id" => 1,
        "external_order_id" => "ORDER-123",
        "amount_ghs" => 1250.00, // send GHS; server converts
        "currency" => "GHS",
        "customer_first_name" => "Ama",
        "customer_last_name" => "Mensah",
        "customer_email" => "ama@example.com",
        "customer_phone" => "+233500000000",
        "consent_given" => true,
    ],
];
$body = json_encode($payload); // sign the exact JSON string you send
$secret = env('ROHO_API_KEY');
$signature = base64_encode(hash_hmac('sha256', $body, $secret, true));

$response = Http::withHeaders([
    'Authorization' => 'Bearer '.$secret,
    'X-Roho-Signature' => $signature,
    'Content-Type' => 'application/json',
])->withBody($body, 'application/json') // ensure the body matches what you signed
  ->post('http://165.232.104.182/api/financing_applications');

if ($response->failed()) {
    // handle $response->body()
}
```

For `GET /api/institutions`, sign an empty string as the body when computing the signature.

## Key Points
- Send amounts in GHS (`amount_ghs`, `monthly_income_ghs`); the API converts internally.
- Consent is required (`consent_given: true`).
- Use the merchant API key for Bearer auth and request signatures; use the webhook signing secret for verifying incoming webhooks.
