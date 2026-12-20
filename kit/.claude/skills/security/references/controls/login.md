# AUTH — login and session

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| AUTH-01 | 1 | Password stored with a password hash (argon2id, scrypt, bcrypt or PBKDF2) | Look for where the password is stored; plain MD5, SHA-1 and SHA-256 are FAIL | the value in the database is neither the password nor a simple hash | 11.4.2 |
| AUTH-02 | 1 | Limit of login attempts, per account and per origin | Middleware or counter on the login route; check that it applies to all replicas | N wrong passwords in a row start to be refused (429) | 6.3.1 |
| AUTH-03 | 1 | Same response for a nonexistent user and a wrong password | Compare message, status and code path of both cases | both responses are identical, also in "forgot password" | 16.5.1 |
| AUTH-04 | 1 | Session validated on the server at every request | Middleware covers every protected route; none relies on client state | a protected route without a token returns 401 | 7.2.1 |
| AUTH-05 | 1 | New session identifier after login | Look for session regeneration | the cookie changes between before and after login | 7.2.4 |
| AUTH-06 | 1 | Logout invalidates the session on the server | Deleting only the cookie is FAIL | the old token is refused after logout | 7.4.1 |
| AUTH-07 | 1 | Token with expiry, and signature checked with a fixed algorithm | `verify` and not `decode`; algorithm in a list; `none` refused | a token that is expired, tampered with or has `alg: none` returns 401 | 9.1.1, 9.1.2, 9.2.1 |
| AUTH-08 | 1 | Password recovery with a random, single-use, short-lived token | Cryptographic generator; token marked as used; expiry in minutes | using the link twice fails | 6.4.1, 6.4.3 |
| AUTH-09 | 1 | Password of at least 8 characters (15 recommended), accepts 64 or more, refuses the most common ones | Validation on the server | "12345678" is refused; a long phrase is accepted | 6.2.1, 6.2.4, 6.2.9 |
| AUTH-10 | 1 | No default account or password | Seeds, migrations and installation documentation | admin/admin does not exist in production | 6.3.2 |
| AUTH-11 | 2 | Second factor available, mandatory for administrators | Login flow and recovery flow, which must not bypass it | recovering the password does not waive the second factor | 6.3.3, 6.4.3 |
| AUTH-12 | 2 | Expiry by inactivity and maximum session time | Session and refresh token configuration | a session idle beyond the limit requires a new login | 7.3.1, 7.3.2 |
| AUTH-13 | 2 | New authentication before changing email, password or second factor | Account change route | changing the email without giving the password fails | 7.5.1 |
| AUTH-14 | 2 | A disabled account loses access immediately | Sessions and tokens linked to the account are revoked | a disabled user's token returns 401 | 7.4.2 |
| AUTH-15 | 2 | Login attempts, successful or not, are logged without the password | Log call in the login flow | a failure creates an entry with date, account and origin | 16.3.1 |
