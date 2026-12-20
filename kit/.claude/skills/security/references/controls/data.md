# DATA — leaks and cryptography

First list the sensitive data in scope and follow each item: input, database, log, response, backup, third parties. Leaks usually happen
in the secondary paths.

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| DATA-01 | 1 | Secrets outside the code, the history and the images | gitleaks on the whole history; `Dockerfile` and CI | `security-scan.sh --quick` with no findings | 13.3.1 |
| DATA-02 | 1 | Logs without password, token, ID document, card or full body | Log calls with `req.body`, `headers` or a user object; error and analytics tools | login and errors do not record the sensitive value | 16.2.5 |
| DATA-03 | 1 | A response with personal data is not cached | `Cache-Control: no-store`; CDN rules per route | the authenticated response has `no-store` | 14.2.2, 14.3.2 |
| DATA-04 | 1 | A private file is not at a public address | Bucket, static folder; signed URL with short expiry and authorization when issued | the link expires; access without a session fails | 8.2.2 |
| DATA-05 | 1 | Real data kept out of tests, seeds and test environments | Fixtures, dumps in the repository | fixtures have only fictitious data | 14.2.4 |
| DATA-06 | 1 | Secret values generated with a cryptographic generator | `Math.random`, `random` and dates in tokens are FAIL | tokens are not sequential | 11.5.1 |
| DATA-07 | 1 | Authenticated encryption from a known library (AES-GCM, ChaCha20-Poly1305) | ECB, DES, RC4, CBC without authentication or a custom algorithm are FAIL; the IV is never reused | changing one byte of the ciphertext causes an error | 11.2.1, 11.3.1, 11.3.2, 11.3.3 |
| DATA-08 | 1 | Key kept apart from the encrypted data, and only on the server | A key in the code, in the client, in the same database or in the same backup is FAIL | access to the database is not enough to decrypt | 13.3.1, 13.3.2 |
| DATA-09 | 1 | Decrypting requires authorization | A route that returns plain text follows ACC-01; the decryption error is generic | a user without permission does not receive the plain text | 8.2.2 |
| DATA-10 | 2 | Sensitive data encrypted at rest and in backups | Database and storage configuration; the most critical field encrypted in the application | reading the table directly does not show the value | 14.2.4 |
| DATA-11 | 2 | Key rotation planned | Key version stored with the data; written procedure | old data is readable after the change | 11.1.1, 11.2.2 |
| DATA-12 | 2 | Retention and deletion defined (GDPR, LGPD) | The deletion routine reaches copies, search index and third parties | deleting the account removes or anonymizes everywhere | 14.2.4 |
| DATA-13 | 2 | Personal data is not sent to analytics, ads or third-party AI without a recorded decision | SDKs and external calls; parameters sent | the external call does not contain the field | 14.2.3 |
