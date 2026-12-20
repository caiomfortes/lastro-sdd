# ACC — authorization

Authentication says who it is. Authorization says whether they may. Scanners do not detect missing authorization: this area is always
read manually. List the routes in scope and fill in one line for each.

| ID | Level | Control | How to verify in the code | Test | ASVS |
|---|---|---|---|---|---|
| ACC-01 | 1 | Every route that receives an ID checks the object owner | The query filters by user or organization, not only by ID | user A requests B's resource: 403 or 404 | 8.2.2 |
| ACC-02 | 1 | A nested route checks every level | In `/companies/5/orders/9`, does order 9 belong to company 5? | combining your own company with someone else's order fails | 8.2.2 |
| ACC-03 | 1 | An administrative function requires a role, on the server | Check in the route or service, not only in the menu | a regular user calls the admin route: 403 | 8.2.1, 8.3.1 |
| ACC-04 | 1 | The rule applies to all methods of the route | GET protected with PUT or DELETE forgotten is FAIL | repeat the ACC-01 test with GET, PUT, PATCH and DELETE | 8.2.1 |
| ACC-05 | 1 | The client cannot write a privileged field | List of accepted fields; `{...req.body}` and `fields = '__all__'` are suspicious | sending `role`, `is_admin`, `user_id` or `balance` has no effect | 8.2.3, 15.3.3 |
| ACC-06 | 1 | The response has only the fields the requester may see | Explicit serializer; returning the whole record is FAIL | the JSON has no hash, token or internal field | 8.2.3, 15.3.1 |
| ACC-07 | 1 | Access denied by default | A new route is protected from the start; public ones are in a list | a route without annotation returns 401 | 8.2.1 |
| ACC-08 | 1 | A database accessed directly from the browser has row-level rules | RLS or Security Rules on every table; `service_role` only on the server | the public key cannot read another user's record | 8.2.2 |
| ACC-09 | 2 | Isolation between organizations in queries, cache, queues and files | Cache key and file path include the organization | organization A cannot get B's data through any of these paths | 8.4.1 |
| ACC-10 | 2 | Export, search, report and download follow the same rule | These are the most forgotten paths; check each one | A's export has no rows from B | 8.2.2 |
| ACC-11 | 2 | Denied access is logged | Log on refusal, with user, resource and origin | a refusal creates a log entry | 16.3.2 |
