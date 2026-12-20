# Attack tests

Write them as normal project tests. Each file in `controls/` has, in the "Test" column, the expected result of the control. Name: the feature's REQ, if
there is one, and the control ID.

```
test_f007_req_021_acc_01_order_of_another_user_returns_404
test_sec_api_07_login_blocks_after_limit
```

## Minimum set per type of route

| Route | Tests |
|---|---|
| Any protected route | no token; expired token; tampered token (AUTH-04, AUTH-07) |
| Receives an ID | user A with B's resource, in GET, PUT, PATCH and DELETE (ACC-01, ACC-04) |
| Administrative | regular user (ACC-03) |
| Creates or changes | privileged field in the body; changed price or owner (ACC-05, WEB-01) |
| Accepts text | quotes, `{"$ne": null}`, `../`, `<img onerror>` (API-05, API-06, WEB-04) |
| Login, recovery, sign-up | repetition until 429; same response for a nonexistent account (API-07, AUTH-03) |
| List | excessive `limit`; items of another organization (API-08, ACC-09) |
| Upload | content different from the extension; size above the limit (API-10) |
| Webhook | no signature; wrong signature; repeated event (INT-02, INT-03) |
| Receives a URL | `localhost`, `169.254.169.254`, redirect to an internal IP (INT-05) |
| Pays, redeems or reserves | two simultaneous requests; skipped step (API-12, API-13) |
| Uses a session cookie | POST with another origin (WEB-05) |

Test authorization in integration, with real database and middleware. With a mock, the test passes even when the check does not exist.

These tests run only against the project's own local or test environment.
