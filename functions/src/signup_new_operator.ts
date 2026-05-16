// =============================================================================
// signupNewOperator — Callable provisioning for invited operators.
//
// HTTPS Callable (onCall, Gen 2, asia-south1).
//
// CALLER:  A Google-signed-in user who has just authenticated with their
//          invited Google account but has no shopId/role custom claim yet.
//          The shopkeeper_app calls this function once after Google Sign-In
//          when OpsAuthController detects the operator is in the
//          "unauthorized" state (no shopId claim).
//
// AUTH CONTRACT:
//   - request.auth must be set (Google-signed user).
//   - email_verified must be true on the caller's token. Firebase Google
//     Sign-In already gates this — Google never issues an unverified email.
//   - No claim is required. This is the bootstrap path — the user has not
//     yet been provisioned.
//
// IDEMPOTENCY:
//   - If the caller already has a shopId+role claim, the function returns
//     {alreadyProvisioned: true, shopId, role} without writing.
//   - If no pending invite matches the caller's email across any shop,
//     returns {provisioned: false, reason: 'no_invite'}. The client surfaces
//     this as the "not authorized" state.
//
// ON MATCH:
//   1. /shops/{shopId}/operators/{request.auth.uid} doc is created
//      with {uid, shopId, role, displayName, email, joinedAt}.
//   2. Custom claims {shopId, role} are set on the caller via Admin SDK.
//   3. The pending invite doc is deleted from
//      /shops/{shopId}/operators/{pending_doc_id}.
//   4. Audit row written to
//      /system/operator_provisioning_log/{shopId}/{auto-id}.
//
// SECURITY:
//   - Clients NEVER set custom claims directly. Only Admin SDK does.
//   - The Firestore rule for /shops/{shopId}/operators requires
//     callerRole()=='bhaiya' for client writes — so a non-bhaiya cannot
//     create or modify operator docs from the client. This function uses
//     Admin SDK, which bypasses rules, so it can write any operator doc.
//   - The bhaiya-creates-pending-invite step (UI flow in
//     apps/shopkeeper_app/lib/features/settings) is unchanged: a bhaiya
//     authorises an invitee by writing /shops/{shopId}/operators/pending_X
//     with their email + role; this function later promotes that pending
//     doc to a real operator entry keyed by the invitee's UID.
//
// WHY CALLABLE (NOT auth blocking trigger):
//   firebase-functions v2 identity blocking functions
//   (beforeUserCreated / beforeUserSignedIn) require Google Cloud Identity
//   Platform (GCIP), which is a paid upgrade per the Firebase Blaze plan
//   docs. Yugma Dukaan's free-tier posture (CLAUDE.md "free features only")
//   forbids the paid upgrade. A callable invoked at sign-in time from the
//   client provides the same security guarantee (Admin SDK sets claims; the
//   client cannot) without the paid dependency. The callable also avoids
//   the rare-but-real blocking-function provisioning race where setCustomUserClaims
//   inside a blocking function silently no-ops if the token has already
//   been minted.
//
// See also:
//   - docs/runbook/operator_provisioning.md (updated to describe the actual flow)
//   - firestore.rules — /shops/{shopId}/operators rule
// =============================================================================

import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';

export const signupNewOperator = onCall(
  {
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 30,
    // Same App Check posture as the other operator-facing callables
    // (provisionNewShop, generateWaMeLink). Rejects calls from
    // unattested clients.
    enforceAppCheck: true,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Sign in with Google first.');
    }

    const callerUid = request.auth.uid;
    const callerEmail = (request.auth.token?.email as string | undefined)?.toLowerCase();
    const emailVerified = request.auth.token?.email_verified === true;
    const signInProvider =
      (request.auth.token?.firebase as { sign_in_provider?: string } | undefined)
        ?.sign_in_provider;

    // ---- Idempotency: already provisioned? ----
    //
    // Codex r6 fix: do NOT short-circuit on claims alone. With the
    // claims-before-batch order (codex-r4 fix), `setCustomUserClaims` can
    // succeed but the following Firestore batch fail transiently — leaving
    // the user with shopId+role claims but NO `/shops/{shopId}/operators/{uid}`
    // doc. Returning `alreadyProvisioned: true` here would let the client
    // proceed to read the operator doc, find null, and surface unauthorized
    // — stuck without manual repair.
    //
    // Verify the operator doc actually exists at the claimed path before
    // declaring victory. If claims present but doc missing → fall through to
    // the normal invite-match flow, which will run the batch again (and the
    // existing-doc recovery branch handles the case where the operator doc
    // is later found to exist after all).
    const db = admin.firestore();
    const existingShopId = request.auth.token?.shopId as string | undefined;
    const existingRole = request.auth.token?.role as string | undefined;
    if (
      existingShopId &&
      existingShopId.length > 0 &&
      existingRole &&
      ['bhaiya', 'beta', 'munshi'].includes(existingRole)
    ) {
      const opDocSnap = await db
        .collection('shops')
        .doc(existingShopId)
        .collection('operators')
        .doc(callerUid)
        .get();
      if (opDocSnap.exists) {
        logger.info('signupNewOperator: caller already provisioned', {
          callerUid,
          shopId: existingShopId,
          role: existingRole,
        });
        return {
          alreadyProvisioned: true,
          shopId: existingShopId,
          role: existingRole,
        };
      }
      logger.warn(
        'signupNewOperator: claim present but operator doc missing — ' +
          'falling through to re-provision (recovery from prior partial commit)',
        {
          callerUid,
          shopId: existingShopId,
          role: existingRole,
        },
      );
      // Fall through to the invite-match + batch flow. The existing-doc
      // recovery branch later in this function will handle the case where
      // the doc reappears between this check and the batch commit.
    }

    if (!callerEmail) {
      throw new HttpsError(
        'failed-precondition',
        'Caller has no email on their token. Sign in with Google.',
      );
    }
    if (!emailVerified) {
      // Google Sign-In always sets email_verified=true; this is a
      // defense-in-depth check against an alternate provider being added later.
      throw new HttpsError(
        'failed-precondition',
        'Email must be verified before provisioning. Re-sign in with Google.',
      );
    }
    if (signInProvider !== 'google.com') {
      // Operators must use Google Sign-In per S4.1. Anonymous or phone
      // sessions are customer-tier and must never reach the operator
      // provisioning surface.
      throw new HttpsError(
        'permission-denied',
        `Operator provisioning requires Google Sign-In (got '${signInProvider}').`,
      );
    }

    // db was acquired in the idempotency check above; reuse it.

    // ---- Search every shop for a matching pending invite ----
    //
    // The pending invite doc id is `pending_{timestamp}` per the
    // settings_screen UI, and the doc body carries {email, role, shopId,
    // displayName, status: 'pending_invite'}. We use a collectionGroup
    // query over the `operators` sub-collection and filter by email +
    // status. Only one match should exist; if multiple, we take the
    // newest one and warn.
    const inviteSnap = await db
      .collectionGroup('operators')
      .where('status', '==', 'pending_invite')
      .where('email', '==', callerEmail)
      .get();

    if (inviteSnap.empty) {
      logger.info('signupNewOperator: no pending invite for caller', {
        callerUid,
        callerEmail,
      });
      return { provisioned: false, reason: 'no_invite' };
    }

    // If somehow multiple invites match (shouldn't happen — a bhaiya
    // would have to invite the same email across multiple shops), prefer
    // the most recent addedAt and warn so we have a Crashlytics breadcrumb.
    let inviteDoc = inviteSnap.docs[0];
    if (inviteSnap.size > 1) {
      logger.warn('signupNewOperator: multiple pending invites for one email', {
        callerEmail,
        count: inviteSnap.size,
      });
      const sorted = [...inviteSnap.docs].sort((a, b) => {
        const aTs = (a.data().addedAt as admin.firestore.Timestamp | undefined)?.toMillis() ?? 0;
        const bTs = (b.data().addedAt as admin.firestore.Timestamp | undefined)?.toMillis() ?? 0;
        return bTs - aTs;
      });
      inviteDoc = sorted[0];
    }

    const invite = inviteDoc.data();
    const shopId = invite.shopId as string | undefined;
    const role = invite.role as string | undefined;
    const displayName = (invite.displayName as string | undefined) ?? callerEmail;

    if (!shopId || typeof shopId !== 'string' || shopId.length === 0) {
      throw new HttpsError(
        'internal',
        'Pending invite is missing shopId. Ask bhaiya to re-issue the invite.',
      );
    }
    if (!role || !['bhaiya', 'beta', 'munshi'].includes(role)) {
      throw new HttpsError(
        'internal',
        `Pending invite has an invalid role '${role}'. Ask bhaiya to re-issue.`,
      );
    }

    // Reject if an active operator doc already exists at the target UID —
    // would mean a previous provisioning succeeded but the claim was never
    // applied. Surface this explicitly rather than silently overwrite.
    const existingOpRef = db
      .collection('shops')
      .doc(shopId)
      .collection('operators')
      .doc(callerUid);
    // Codex r8 finding #4: setCustomUserClaims REPLACES the entire custom
    // claims map. An invited account that already holds an orthogonal
    // claim (e.g. yugmaAdmin issued by provisionNewShop or by Yugma Labs
    // ops) would silently lose it the moment we call setCustomUserClaims
    // with just {shopId, role}. Read the user's existing claims first and
    // merge — only shopId+role are owned by this function.
    const existingUserRecord = await admin.auth().getUser(callerUid);
    const existingCustomClaims =
      (existingUserRecord.customClaims as Record<string, unknown> | undefined) ??
      {};
    const mergedClaims = { ...existingCustomClaims, shopId, role };

    const existingOpSnap = await existingOpRef.get();
    if (existingOpSnap.exists) {
      // Re-issue claims to recover from the "claim missing but doc exists"
      // case — common when an operator was provisioned manually before
      // this function landed.
      await admin.auth().setCustomUserClaims(callerUid, mergedClaims);
      // Best-effort delete the pending invite if it's still around.
      try {
        await inviteDoc.ref.delete();
      } catch (err) {
        logger.warn('signupNewOperator: pending invite delete failed', {
          err: err instanceof Error ? err.message : String(err),
        });
      }
      logger.info('signupNewOperator: re-issued claims for existing operator doc', {
        callerUid,
        shopId,
        role,
      });
      return { provisioned: true, shopId, role, reissued: true };
    }

    // ---- Provisioning: claims first, then Firestore batch ----
    //
    // Order matters for failure-mode recovery:
    //   1. Set custom claims FIRST. If this fails, the pending invite still
    //      exists and the operator can retry — no data is in an inconsistent
    //      state. The operator doc has not been created yet, so there is
    //      nothing to roll back.
    //   2. Commit the batch (create operator doc, delete invite) AFTER claims
    //      succeed. If the batch fails, the operator already has claims and
    //      can sign in — the next sign-in will find the invite gone (or if the
    //      operator doc was written before the delete failed, it is valid).
    //
    // Previous order (batch then claims) left operators stuck: invite deleted,
    // operator doc present, but no working claim → every subsequent sign-in
    // returned "no_invite" and required manual admin repair.
    //
    // Codex r8 #4: pass the merged claims so we don't wipe pre-existing
    // orthogonal claims (yugmaAdmin, etc).
    await admin.auth().setCustomUserClaims(callerUid, mergedClaims);

    // ---- Atomic Firestore writes ----
    const batch = db.batch();

    batch.set(existingOpRef, {
      uid: callerUid,
      shopId,
      role,
      displayName,
      email: callerEmail,
      joinedAt: admin.firestore.FieldValue.serverTimestamp(),
      status: 'active',
    });

    // Delete the pending invite doc only AFTER claims are set.
    batch.delete(inviteDoc.ref);

    await batch.commit();

    // Best-effort audit — never blocks the success return.
    try {
      await db
        .collection('system')
        .doc('operator_provisioning_log')
        .collection(shopId)
        .add({
          provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
          shopId,
          operatorUid: callerUid,
          operatorEmail: callerEmail,
          role,
          inviteDocPath: inviteDoc.ref.path,
        });
    } catch (err) {
      logger.error('signupNewOperator: audit log write failed (non-fatal)', {
        callerUid,
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
    }

    logger.info('signupNewOperator: provisioned successfully', {
      callerUid,
      shopId,
      role,
    });

    // Client should sign out + back in (or call user.getIdToken(true)) so
    // the refreshed token carries the new shopId+role claim. The
    // shopkeeper_app surfaces a "almost there — refreshing your access"
    // banner during that brief window.
    return { provisioned: true, shopId, role };
  },
);
