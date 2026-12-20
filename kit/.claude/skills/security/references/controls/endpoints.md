# API — endpoints, methods and abuse

Start with the inventory: method, path, public or protected, accepted body, limit.

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| API-01 | 1 | GET does not change state | GET routes that write, delete or send are FAIL: links, prefetching and bots trigger them | no GET changes the database | 3.5.3 |
| API-02 | 1 | Sensitive data does not go in the URL | A token, ID document, email or password in the query string stays in history, logs and the Referer header | login and search by document use the body | 14.2.1 |
| API-03 | 1 | Each route accepts only the expected methods | `app.all`, a route with no method restriction, a method override header (`X-HTTP-Method-Override`) | an unexpected method returns 405 | 3.5.3, 13.4.4 |
| API-04 | 1 | Input validated by schema on the server | Type, size, range and format; body, query, path and headers | a wrong type returns 4xx, never 500 | 2.2.1, 2.2.2 |
| API-05 | 1 | Parameterized query | Concatenation in SQL, dynamic ORDER BY, `raw`; in NoSQL, an object coming from the body | quotes and `{"$ne": null}` do not change the query | 1.2.4 |
| API-06 | 1 | Input does not reach a command, file path or `eval` | `exec`, `system`, `open` with a user value | `../` and `;` are refused | 1.2.5, 1.3.2, 5.3.2 |
| API-07 | 1 | Request limit on login, recovery, sign-up, email or SMS sending and expensive routes | Limit per account and per IP; counter shared between replicas; real IP obtained from a trusted proxy | exceeding the limit returns 429 | 2.4.1, 6.3.1, 15.3.4 |
| API-08 | 1 | Body, page and batch size limited | Server limit and maximum value of `limit` | `limit=100000` is reduced; a large body returns 413 | 5.2.1, 15.2.2 |
| API-09 | 1 | Generic error for the client, details only in the log | Global handler; stack trace, SQL or path in the response is FAIL | a forced error shows no internal detail | 16.5.1 |
| API-10 | 1 | Upload checks content, extension and size; the server generates the name | Validating only `Content-Type` is FAIL; the public folder does not execute files | HTML renamed to .png is refused | 5.2.1, 5.2.2, 5.3.1 |
| API-11 | 1 | No forgotten route: old version, debugging, internal documentation, metrics | Compare the inventory with the registered routes | `/debug`, `/metrics` and old versions do not respond publicly | 13.4.5, 15.2.3 |
| API-12 | 2 | The business flow resists repetition and concurrency | Payment, coupon and stock with a transaction, lock or idempotency key | two simultaneous requests do not spend the balance twice | 2.3.3, 2.3.4 |
| API-13 | 2 | Steps cannot be skipped | The server stores the step; it does not rely on the order of the screens | calling "complete" without "pay" fails | 2.3.1 |
| API-14 | 2 | GraphQL with depth and cost limits, introspection off in production | Server configuration; batches of login mutations | a deeply nested query is refused | 4.3.1, 4.3.2 |
| API-15 | 2 | A failure does not grant access | A `catch` that carries on; if the permission service is down, deny | with the service unavailable, access is denied | 16.5.3 |
