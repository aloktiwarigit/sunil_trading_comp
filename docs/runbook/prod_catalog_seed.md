# Production catalog seed — runbook (A6)

Routine operation: copy the shop document plus catalog collections
(inventory, curatedShortlists, theme, golden_hour_photos metadata) from a source env
(dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.

> **Why this exists.** Production catalog is empty until the product team
> approves the dev→prod copy. This is a manually triggered, audited operation
> with a sandbox dry-run preview. It is not part of any auto-deploy.
>
> **voiceNotes are NOT seeded** — voice-note docs may contain customer/project
> references, attachment IDs, and optional transcripts that are not safe to
> copy wholesale. Voice note references (`voiceNoteIds`, `greetingVoiceNoteId`)
> are stripped from seeded inventory/theme docs. Operators must record and
> upload voice notes directly in the prod environment via the Shopkeeper app.

---

## Trigger

Run this when **all** are true:

- Product team has approved seeding dev catalog content into prod for the
  named tenant (record the approval in the PR or Slack thread used to
  authorize the run).
- The source env (`dev` or `staging`) for the named `shopId` has been
  reviewed by Sunil-bhaiya / Sunita-ji and signed off as the catalog they
  want customers to see on Day 1.
- For commit mode, dest env is `yugma-dukaan-prod` AND `/shops/{shopId}`
  has already been created by the shop provisioning flow with a non-empty
  `ownerUid` plus `/shops/{shopId}/operators/{ownerUid}`.
- The prod catalog collections are empty at
  `/shops/{shopId}/{inventory,curatedShortlists,theme,golden_hour_photos}`,
  OR an explicit decision has been logged to overwrite existing prod catalog
  docs by ID.

Do **not** run this to "fix" an in-flight customer flow. The seed overwrites
docs by ID; mid-flight customers may see partial state. For corrective
patches, use a per-doc Firestore Console edit instead.

---

## Containment — dry-run first, always

Every run starts in dry-run mode. Use the workflow dry-run path when local
service-account files are unavailable; use the local CLI path when you need to
inspect the sandbox before opening GitHub Actions.

### GitHub dry-run preview

1. Navigate to GitHub -> Actions -> **Seed — production catalog** -> Run workflow.
2. Inputs:
   - `mode` = `dry-run`
   - `confirm` = `DRY-RUN` (literal string)
   - `shop_id` = e.g. `sunil-trading-company`
   - `src_env` = `dev` (or `staging`)
3. Click Run.

### Local dry-run preview (recommended before every prod run)

```bash
# Place SA keys somewhere outside the repo. Both must exist.
# - sa-src.json: reader on yugma-dukaan-dev (or yugma-dukaan-staging)
# - sa-dest.json: writer on yugma-dukaan-prod
export GOOGLE_APPLICATION_CREDENTIALS_SRC=$HOME/.gcp/sa-dev.json
export GOOGLE_APPLICATION_CREDENTIALS_DEST=$HOME/.gcp/sa-prod.json

cd tools
npm install
npm run seed-prod-catalog -- \
  --src-env dev \
  --dest-env prod \
  --shop-id sunil-trading-company
```

Output goes to `/sandbox/sunil-trading-company/{collection}/...` in
`yugma-dukaan-prod`. Dry-run mode may create `/sandbox/{shopId}`; commit mode
must never be used to create `/shops/{shopId}`. Inspect the sandbox tree in
Firebase Console:

```
firestore-prod / sandbox / sunil-trading-company / inventory / sku-...
                                                / curatedShortlists / shaadi
                                                / theme / current
                                                / golden_hour_photos / gh-...
```

Verify:

- Counts in the dry-run summary match what's expected from dev.
- No SKIP entries exceed the count expected from PII filtering (catalog
  collections should normally have 0 skips — investigate if non-zero).
- A spot-check of three SKU docs matches the dev source.
- Theme doc colors match the locked `frontend-design-bundle` palette
  (no `#FF00FF` / synthetic-shop sentinel values).

After review, **delete the sandbox tree** before the real seed:

```bash
# In Firebase Console: delete /sandbox/{shopId} (recursive).
# Or via gcloud:
firebase firestore:delete "sandbox/sunil-trading-company" --recursive --project yugma-dukaan-prod --yes
```

---

## Resolution — commit via workflow_dispatch

After a clean dry-run review, run the workflow:

1. Navigate to GitHub → Actions → **Seed — production catalog** → Run workflow.
2. Inputs:
   - `mode` = `commit`
   - `confirm` = `SEED-PROD` (literal string)
   - `shop_id` = e.g. `sunil-trading-company`
   - `src_env` = `dev` (or `staging`)
3. Click Run.

The workflow:

- Validates `mode == commit` and `confirm == SEED-PROD`.
- Loads `FIREBASE_DEV_SA_KEY` (or `FIREBASE_STAGING_SA_KEY`) and
  `FIREBASE_PRODUCTION_SA_KEY` from repo secrets.
- Sets `YUGMA_ALLOW_PROD_COMMIT=1` and runs the script with `--commit`.
- Verifies `/shops/{shopId}` and `/shops/{shopId}/operators/{ownerUid}` already
  exist from the provisioning flow and that `shopLifecycle == 'active'`, then
  writes sanitized shop identity fields and catalog docs to `/shops/{shopId}/...`.
  Destination lifecycle and live operational fields remain destination-owned.
- Writes a synchronous audit row to `/system/catalog_seed_log/runs/{seedId}`
  with `{seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped,
  perCollection, seededByUid: 'system_catalog_seeder', seededAt}`.
- Removes the SA keys from the runner.

**On success:** verify the audit row exists and the doc counts match the
dry-run summary. Inform the requester (Slack thread, PR comment).

**On failure:** the script exits non-zero; the workflow marks the run as
failed. Read the failed step's logs. Do **not** re-run blindly — failures
mid-batch leave a partial write to `/shops/{shopId}/`. Inspect the audit
collection (no row will have been written if the script aborted before
the audit step) and the affected collections, then either:

- Roll forward: fix the cause, run dry-run again, re-run commit (the
  script overwrites by doc ID, so re-runs are idempotent for the docs
  it managed to copy).
- Roll back: manually delete the partially-written docs from prod via
  Firebase Console, then start over from the dry-run step.

---

## Post-mortem

Routine op — no post-mortem required for successful runs. The audit row
at `/system/catalog_seed_log/runs/{seedId}` is the durable record (rules
SEC006 makes this readable to platform admin claims only).

For failed runs that required a manual roll-back, write a one-paragraph
note in the runbook history below describing what failed and what was
rolled back, so the next operator has context.

### Run history

| Date | shopId | src→dest | Outcome | Notes |
|---|---|---|---|---|
| _add rows here_ | | | | |

---

## Related

- Script: `tools/src/seed_prod_catalog.ts`
- Workflow: `.github/workflows/seed-prod-catalog.yml`
- Rules covering audit collection: `firestore.rules` `/system/{docId}` (SEC006)
- Sister runbook (deploy gate): `.github/workflows/deploy-production.yml`
