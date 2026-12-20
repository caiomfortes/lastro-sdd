# Five typical flaws of apps made with AI

> Loaded only when `/security` runs.
>
> They appear often in AI-generated applications for one reason: the model does what was asked, and nobody asks for access to be locked. Security has no visual
> result, so it is left out of the prompt.

## 1. RLS disabled in Supabase / Firebase

**What it is.** In these services, the database talks **directly to the browser**, with no server filtering in between. Row Level Security is the rule that says
"this user sees only their own data". Without it, anyone with the browser console open can read the whole table.

**How to detect.**

```
grep -rn "createClient\|supabase\|firebase" --include=*.{ts,js,tsx,jsx} src/ | head
```

If the client is created in the frontend, every table it queries needs RLS enabled. Ask the user for the list of tables and confirm them one by one. This can be
checked only in the dashboard or in the migrations.

**Fix.**

```sql
ALTER TABLE public.your_table ENABLE ROW LEVEL SECURITY;
```

This closes access for those who are not logged in. Then configure the *policies* per user.

The `service_role` key **never** goes to the frontend: it ignores all RLS. In the browser, use only `anon`.

## 2. Authorization decided in the frontend

**What it is.** The permission is checked in the browser: an `if` that hides the admin button, a route that does not appear in the menu. The user opens the inspector,
changes the state and becomes an admin.

**How to detect.**

```
grep -rn "isAdmin\|role ===\|user.role\|hasPermission" --include=*.{ts,tsx,js,jsx} src/
```

For each occurrence, ask: **does this same check exist on the server?** If the answer is "the frontend does not let them get there", it is a flaw.

**Fix.** Hiding in the frontend is user experience. Blocking on the server is security. Both must exist.

## 3. Route that looks up by ID without checking the owner (IDOR)

**What it is.** `GET /api/orders/123` returns order 123 to anyone authenticated, without checking whether the order belongs to that user. The attacker changes the number.

It is **item number 1** of the OWASP API Security Top 10, under the name *Broken Object Level Authorization*.

**How to detect.** List every endpoint that receives an identifier and check that the query filters by the user:

```python
# wrong: authenticated, but not authorized
order = Order.objects.get(id=order_id)

# right: the filter carries the authorization
order = Order.objects.get(id=order_id, user=request.user)
```

Pay special attention to nested routes (`/clinics/5/patients/9`), where it is common to check the first ID and forget the second.

**Fix.** Filter by owner in the query itself, and a test that tries to access another user's resource and expects 403 or 404.

## 4. Exposed secret key

**What it is.** When the frontend is compiled, **every environment variable becomes JavaScript that anyone can read in the inspector**. Prefixes such as `VITE_`,
`NEXT_PUBLIC_` and `REACT_APP_` are public by definition.

**How to detect.**

```
gitleaks detect --source . -v
grep -rn "VITE_.*\(KEY\|SECRET\|TOKEN\)\|NEXT_PUBLIC_.*\(KEY\|SECRET\)" src/
git ls-files | grep -E '(^|/)\.env($|\.)' | grep -v example
```

**Fix: BFF pattern (Backend for Frontend).** The frontend never talks to the third-party API. It talks to **your** endpoint, and your server keeps the key.

```
browser → your backend (keeps the key) → third-party API
```

Put `.env` in `.gitignore` **before** the first commit.

**If a key appeared, it has leaked.** Deleting the commit does not solve it: the history keeps it. Revoke it and create another.

## 5. Trusting everything users type

**What it is.** Input without validation becomes XSS. Upload without a type check becomes arbitrary file execution. An endpoint without a request limit allows brute force.

**How to detect.**

```
grep -rn "dangerouslySetInnerHTML\|v-html\|innerHTML *=" src/
grep -rn "upload\|multipart\|FileField\|multer" --include=*.{py,ts,js} .
```

For each endpoint that receives data: is there a validation schema? Is there a size limit?

**Fix.**

- Schema validation on the server (zod, pydantic, serializer). The frontend validates for usability; the server validates for security.
- Upload: check the real file type, not the extension or the `Content-Type` sent. Limit the size. Store it outside the publicly served root.
- Request limit on login, password recovery, verification and any expensive endpoint.
- Escape user data before rendering.

## Quick audit prompt

When the user wants only a quick pass, without installing anything:

> Review this code for the five most common flaws in AI-generated apps: (1) Supabase/Firebase tables without RLS; (2) authorization decided in the frontend instead of the
> server; (3) routes that look up by ID without checking the owner; (4) secrets exposed in the code or the bundle; (5) input without validation and upload without a type
> check. List each finding with file, line and fix.
