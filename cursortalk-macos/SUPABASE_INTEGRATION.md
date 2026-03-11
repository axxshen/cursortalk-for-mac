# CursorTalk Native Supabase Integration

This native macOS build talks directly to the CursorTalk licensing API hosted on Supabase Edge Functions.

Client entry point:

- `Sources/Commerce/LicenseManager.swift`

Current API base:

- `https://hnldcnlatkhlkwurvxqh.supabase.co/functions/v1`

Endpoints used by the native app:

- `POST /trial-start`
- `POST /license-refresh`
- `POST /license-activate`
- `POST /license-deactivate`
- `POST /checkout-create`
- `POST /customer-portal`

Current native local state:

- `~/Library/Application Support/com.aoshen.cursortalk.native/commerce.json`

Persisted local fields:

- `installation_id`
- `first_run_at`
- `hardware_id`
- `trial_started_at`
- `trial_expires_at`
- `license_key`
- `last_validated_at`
- cached `entitlement`

Behavior:

- Trial is synced by `hardware_id`
- Checkout sends `installation_id`, `device_name`, and `hardware_id`
- Access is cached locally and refreshed against Supabase
- License activation/deactivation is handled from the native app
