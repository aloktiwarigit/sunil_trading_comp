You are implementing Phase A (P0) production readiness for Yugma Dukaan — infrastructure stream.
Branch off from main into a worktree: feat/prod-readiness-A3-infra

CONTEXT:
- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A6, A7, A12

MODEL: Opus 4.7

AUTONOMY INSTRUCTION: Implement autonomously. Use codex exec for any non-obvious decision.
These are mostly mechanical/safe gates. A6 seed script must NOT write to prod (dry-run only by default).

=== GATE A6: Production catalog seed script ===

Problem: yugma-dukaan-prod has 0 inventory, 0 curatedShortlists, 0 theme docs.
Must be seeded from dev before pilot.

Work:
1. Read tools/src/seed_synthetic_shop_0.ts fully — understand the seeder pattern.
2. Read .github/workflows/deploy-production.yml — understand the workflow_dispatch + confirmation gate pattern.

3. Create tools/src/seed_prod_catalog.ts:
   - CLI args: --src-env (dev|staging), --dest-env (prod|staging), --shop-id, --dry-run (default: true), --commit (enables actual write)
   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
   - PII scrubbing: SKIP any doc where fields contain: customerPhone, customerName, customerUid (not operator), any field matching /phone|name|uid|email/ with non-system values
   - Dry-run mode: write to /sandbox/{shopId}/{collection} in dest env (not actual /shops/{shopId})
   - Commit mode: write to /shops/{shopId}/{collection} in dest env (gated by --commit flag)
   - Preserve doc IDs, normalize timestamps to serverTimestamp()
   - Output: clear log of docs copied/skipped/scrubbed

4. Add to tools/package.json scripts: "seed-prod-catalog": "ts-node src/seed_prod_catalog.ts"

5. Create .github/workflows/seed-prod-catalog.yml:
   - trigger: workflow_dispatch only
   - inputs: confirm (must equal 'SEED-PROD'), shop_id, src_env
   - uses FIREBASE_PRODUCTION_SA_KEY secret (mirror deploy-production.yml pattern exactly)
   - runs: npm run seed-prod-catalog -- --shop-id ${{ inputs.shop_id }} --src-env ${{ inputs.src_env }} --dest-env prod --commit
   - NOTE: the --commit flag is ONLY set when the workflow runs (never by default in script)

6. Create docs/runbook/prod_catalog_seed.md following kill_switch_response.md section structure:
   - Trigger: "Product team has approved seeding dev catalog content to prod"
   - Containment: "Dry-run first (workflow without --commit), review output"
   - Resolution: "After dry-run review, run with --commit via GitHub Actions workflow_dispatch"
   - Post-mortem: N/A (routine op); log to /system/catalog_seed_log/{auto}

7. Add audit logging to seed_prod_catalog.ts:
   - On commit run: write to /system/catalog_seed_log/{auto} with { seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped, seededByUid: 'system_catalog_seeder', seededAt: serverTimestamp() }

8. Verify: npx tsc --noEmit in tools/ to confirm TypeScript compiles.
   DO NOT actually run the seeder against prod.

Commit A6: "feat(A6): prod catalog seed script + workflow_dispatch gate + runbook"

=== GATE A7: Shopkeeper launcher branding ===

Trivial fix.

Work:
1. Read apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
2. Change android:label="shopkeeper_app" → android:label="Yugma Dukaan Ops"
3. Read apps/customer_app/android/app/src/main/AndroidManifest.xml
4. Verify android:label is already "Yugma Dukaan" or correct branded name. Fix if not.

Commit A7: "fix(A7): shopkeeper launcher label → 'Yugma Dukaan Ops' (Play Store branding)"

=== GATE A12: Secret verification in deploy-production.yml ===

Work:
1. Read .github/workflows/deploy-production.yml fully.
2. Create functions/required_secrets.json: { "secrets": ["JOIN_TOKEN_HMAC_SECRET"] }
3. Add a step to deploy-production.yml BEFORE the functions deploy step:
   - name: "Verify required Cloud Function secrets are set"
   - run: |
       SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
       for SECRET in $SECRETS; do
         echo "Checking $SECRET..."
         firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
       done
       echo "All required secrets verified."

   IMPORTANT: The step needs the GOOGLE_APPLICATION_CREDENTIALS from the SA key setup earlier in the workflow. It must run AFTER the auth step, before the deploy step.

4. Add a comment explaining the required_secrets.json pattern for future additions.

Commit A12: "feat(A12): verify required CF secrets on every production deploy"

=== DONE CONDITION ===
- Branch feat/prod-readiness-A3-infra has 3 commits
- tsc --noEmit passes in tools/
- No actual prod writes performed
- Workflow file is syntactically valid (test with: act --dry-run if available, or manual YAML lint)

DO NOT touch: functions/src/*.ts (except required_secrets.json new file), any pubspec.yaml, dart files, BaseLayout.astro
DO NOT merge or push. Leave for orchestrator.
