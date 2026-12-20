# NET — HTTPS and server configuration

Some of these items are in the proxy, the CDN or the provider, outside the repository. If there is no configuration file, the verdict is
`NOT VERIFIED`, with the command for the user to run: `./scripts/http-check.sh https://address --external`.

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| NET-01 | 1 | All external access over HTTPS | `http://` URLs in the code and configuration | the HTTP page redirects to HTTPS | 12.2.1 |
| NET-02 | 1 | The API does not silently redirect HTTP to HTTPS | The redirect hides that the client sent the token in plain text; the API must refuse | an HTTP call to the API fails, without redirecting | 4.1.2 |
| NET-03 | 1 | HSTS of at least 1 year | `Strict-Transport-Security` on the server or proxy | header present | 3.4.1 |
| NET-04 | 1 | Only TLS 1.2 and 1.3 | Proxy or provider configuration | a TLS 1.1 connection is refused | 12.1.1 |
| NET-05 | 1 | Certificate always validated in outgoing calls | `verify=False`, `rejectUnauthorized: false`, `InsecureSkipVerify`, `NODE_TLS_REJECT_UNAUTHORIZED=0` are FAIL | an invalid certificate interrupts the call | 12.3.2 |
| NET-06 | 1 | Debugging off in production | `DEBUG`, `NODE_ENV`, framework development mode | the error page shows no debugging information | 13.4.2 |
| NET-07 | 1 | `.git`, `.env`, backups and directory listing inaccessible | Server rules; public folder | `/.git/HEAD` and `/.env` return 404 | 13.4.1, 13.4.3 |
| NET-08 | 2 | WebSocket over `wss`, with Origin and authentication checked | Check in the handshake and authorization per message | a connection from another origin is refused | 4.4.1, 4.4.2 |
| NET-09 | 2 | Proxy headers accepted only from the proxy | `X-Forwarded-For`, `X-Real-IP`; `trust proxy` without a limit | forging the header does not bypass the request limit | 4.1.3, 15.3.4 |
| NET-10 | 2 | Internal traffic encrypted: database, cache, queues, services | Connection string with TLS required | a connection without TLS is refused | 12.3.1, 12.3.3 |
| NET-11 | 2 | Database and admin dashboards outside the public internet | Compose, Terraform, network rules; published ports | the database port does not respond from outside | 13.4.5 |
