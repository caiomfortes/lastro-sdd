# INT — connections between APIs

Make a table of the integrations: destination, who starts it, credential, data sent, data received.

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| INT-01 | 1 | Third-party key only on the server | The browser calls your backend, and the backend calls the third party | browser traffic does not contain the key | 13.3.1 |
| INT-02 | 1 | The webhook checks the signature before processing | HMAC over the raw body, with constant-time comparison | a missing or wrong signature returns 4xx and changes nothing | 13.2.1 |
| INT-03 | 1 | A repeated webhook has no duplicate effect | Event ID stored; event date checked | resending the same event does not create a second credit | 2.3.3 |
| INT-04 | 1 | A third-party response is validated as external input | Schema, size and escaping before storing or displaying | a malformed response neither crashes nor injects | 2.2.1 |
| INT-05 | 1 | A URL supplied by the user does not reach the internal network (SSRF) | List of destinations; private and cloud metadata IPs blocked, after resolving DNS | `http://169.254.169.254/` and `localhost` are refused | 1.3.6 |
| INT-06 | 1 | Outgoing call with a timeout and without free redirects | Explicit `timeout`; redirect configuration | a slow third party does not block the application | 15.3.2, 16.5.2 |
| INT-07 | 1 | OAuth with `state`, PKCE and an exact return address | A wildcard in `redirect_uri` is FAIL; `nonce` checked in OIDC | a changed `state` interrupts the login | 10.1.2, 10.2.1, 10.4.1, 10.5.1 |
| INT-08 | 1 | A received token is checked: issuer, audience and expiry | `iss`, `aud`, `exp`; account linked by `sub`, not by email | a token issued for another service is refused | 9.2.1, 9.2.3, 10.5.2 |
| INT-09 | 2 | Own credential and minimum permission per integration | One key with full access for everything is FAIL | the read key cannot write | 13.2.2, 13.3.2 |
| INT-10 | 2 | An internal service authenticates its callers | "It is in the internal network" is not authentication; the user's identity is passed along | an internal call without a credential fails | 13.2.1 |
| INT-11 | 2 | External destinations declared | List in `.spec/security.md`; outgoing traffic restricted on the server when possible | a destination outside the list is blocked | 13.1.1, 13.2.4 |
