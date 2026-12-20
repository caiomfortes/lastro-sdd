# WEB — what the browser lets users change

Everything that runs in the browser can be read and changed by the user: JavaScript, HTML, hidden fields, requests, unprotected cookies
and local storage. Obfuscating or encrypting in the client does not protect it, because the key goes along. The question for each item is:
**does the server repeat this check?**

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| WEB-01 | 1 | Price, discount, role, owner and status are calculated on the server | Compare what the form sends with what the server uses, including hidden and disabled fields | sending `price: 1` does not change the charge | 2.2.2, 8.3.1 |
| WEB-02 | 1 | Data the user may not see is not sent | Hiding with CSS or with an `if` in the client is FAIL; also check the initial state embedded in the page | the HTML and the JSON do not contain the field | 8.2.3, 15.3.1 |
| WEB-03 | 1 | No secret in the client code | `VITE_`, `NEXT_PUBLIC_`, `REACT_APP_`; also search the generated build | a search in the build folder finds no private keys | 13.3.1 |
| WEB-04 | 1 | User data displayed with escaping | `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `\|safe`; `javascript:` links | `<img src=x onerror=alert(1)>` appears as text | 1.2.1, 3.2.2 |
| WEB-05 | 1 | CSRF protection when the session uses a cookie | Anti-CSRF token or Origin check, besides `SameSite`; look for `csrf_exempt` | a POST from another origin is refused | 3.5.1 |
| WEB-06 | 1 | Session cookie with `HttpOnly`, `Secure` and `SameSite` | Framework configuration in production | the `Set-Cookie` header has all three | 3.3.1, 3.3.2, 3.3.4 |
| WEB-07 | 1 | CORS with a fixed list of origins | A reflected origin with `credentials: true` is a serious FAIL | an unknown origin does not receive `Access-Control-Allow-Origin` | 3.4.2 |
| WEB-08 | 1 | Sensitive data kept out of `localStorage`, `sessionStorage` and IndexedDB | Except the session token, if the risk is accepted in `.spec/security.md`; prefer an `HttpOnly` cookie | the storage contains no personal data | 14.3.3 |
| WEB-09 | 1 | Logout clears the client's data | In-memory state, storage, service worker cache | after logout, the back button shows no data | 14.3.1 |
| WEB-10 | 1 | Redirect only to an allowed destination | Parameters `next`, `returnUrl`, `redirect` | `?next=https://other.example` is ignored | 3.7.2 |
| WEB-11 | 2 | `Content-Security-Policy`, `X-Content-Type-Options`, `Referrer-Policy` and `frame-ancestors` | Headers on the server or proxy; `unsafe-inline` weakens the CSP | `./scripts/http-check.sh` | 3.4.3 to 3.4.6 |
| WEB-12 | 2 | `postMessage` checks the origin | `addEventListener('message'` without checking `event.origin` is FAIL | a message from another origin is ignored | 3.5.5 |
| WEB-13 | 2 | Original source code (source map) not publicly accessible | Build configuration | `file.js.map` does not respond in production | 13.4.5 |
| WEB-14 | 2 | Third-party scripts limited and without access to sensitive data | List of external scripts; integrity (SRI) when the version is fixed | the payment page loads only scripts from the list | 14.2.3 |
