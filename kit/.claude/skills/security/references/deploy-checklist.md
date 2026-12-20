# Release checklist

> Read by `/security --deploy`, **in addition to** the level 1 and 2 controls of the areas present.
> Verdicts: `OK` · `FAIL` · `NOT APPLICABLE` · `NOT VERIFIED`. Never `OK` by deduction.

## Running application
- [ ] `./scripts/http-check.sh https://... --external` without `FAIL`
- [ ] Request limit active in the published environment, not only locally
- [ ] RLS or Security Rules checked in the dashboard, table by table
- [ ] Database, cache and dashboards outside the public internet

## Secrets
- [ ] Production secrets different from development ones
- [ ] `gitleaks` with no findings in the whole history
- [ ] Client build without a private key (search the generated folder)

## Supply chain
- [ ] Lockfile versioned and CI installing from it
- [ ] High or critical vulnerability in production resolved, or accepted in `.spec/security.md`

## Operation
- [ ] Login and denied access logs working, with an alert
- [ ] Backup restored in a test at least once
- [ ] Owner and steps defined for revoking each secret
- [ ] No expired exception in `.spec/security.md`

## Process
- [ ] Security CI green on the last PR
- [ ] Findings turned into tasks with a regression test
