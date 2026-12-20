# Security controls standard

One file per area. Load **only** the areas present in the audited scope.

| Area | File | Load when the scope has |
|---|---|---|
| AUTH | `login.md` | login, session, token, password, account recovery |
| ACC | `access.md` | protected route, ID coming from the client, role, multi-tenant |
| API | `endpoints.md` | any route that receives data; GET, POST, upload, query |
| WEB | `browser.md` | web interface, form, cookie, client JavaScript |
| NET | `transport.md` | exposed server, proxy, TLS, WebSocket |
| DATA | `data.md` | personal or financial data, secret, log, cryptography |
| INT | `integrations.md` | call to a third-party API, webhook, OAuth, URL supplied by the user |
| DEP | `../ai-supply-chain.md` | new or updated dependency |

Up to version 3.9, four areas had other codes: ACES is now ACC, NAV is WEB, REDE is NET and DADO is DATA. The numbers are
the same: `ACES-01` in an older spec or test is `ACC-01`.

## Levels

- **1, default.** Applies to every project in which the area exists.
- **2, sensitive.** Added to level 1 when there is personal data, payment, health data or administrative access.
  `/review --deep` and `/security --deploy` always apply 1 and 2.
- **Project-specific.** Additional controls, exceptions and the adopted level are in `.spec/security.md`. To go beyond level 2,
  use ASVS level 3.

## Verdict per control

`OK` (cite file:line) · `FAIL` · `NOT APPLICABLE` (say why) · `NOT VERIFIED` (say what is missing: access to the dashboard, running
application, proxy configuration).

Absence of evidence is not `OK`.

Reference: OWASP ASVS 5.0.0 (CC BY-SA 4.0), ASVS column. The mapping is by topic: meeting these controls is not equivalent to ASVS
certification or compliance.
