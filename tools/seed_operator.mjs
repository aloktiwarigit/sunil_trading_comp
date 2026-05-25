/**
 * One-shot script: look up a Gmail user in Firebase Auth and create/update
 * their Operator document in Firestore so the shopkeeper app authorises them.
 *
 * Usage:
 *   node tools/seed_operator.mjs <email> <role> [shopId]
 *
 * role: bhaiya | beta | munshi
 * shopId defaults to aarav-living-furniture
 *
 * Requires GOOGLE_APPLICATION_CREDENTIALS or `firebase login` via ADC.
 */

import { initializeApp, cert, getApps } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const [, , email, role = 'bhaiya', shopId = 'aarav-living-furniture'] = process.argv;

if (!email) {
  console.error('Usage: node tools/seed_operator.mjs <email> [role] [shopId]');
  process.exit(1);
}

const validRoles = ['bhaiya', 'beta', 'munshi'];
if (!validRoles.includes(role)) {
  console.error(`role must be one of: ${validRoles.join(', ')}`);
  process.exit(1);
}

// Use Application Default Credentials (works with `firebase login --reauth` ADC
// or a service account via GOOGLE_APPLICATION_CREDENTIALS).
if (!getApps().length) {
  initializeApp({ projectId: 'yugma-dukaan-dev' });
}

const auth = getAuth();
const db = getFirestore();

async function main() {
  console.log(`Looking up ${email} in Firebase Auth (project: yugma-dukaan-dev)...`);

  let userRecord;
  try {
    userRecord = await auth.getUserByEmail(email);
  } catch (e) {
    console.error(`User not found in Firebase Auth: ${e.message}`);
    console.error('The user must sign in at least once before the operator doc can be created.');
    process.exit(1);
  }

  const uid = userRecord.uid;
  const displayName = userRecord.displayName ?? email.split('@')[0];
  console.log(`Found: uid=${uid} displayName="${displayName}"`);

  const docRef = db
    .collection('shops')
    .doc(shopId)
    .collection('operators')
    .doc(uid);

  const existing = await docRef.get();
  if (existing.exists) {
    console.log(`Operator doc already exists â€” updating role to "${role}".`);
    await docRef.set({ role }, { merge: true });
  } else {
    console.log(`Creating operator doc at shops/${shopId}/operators/${uid}...`);
    await docRef.set({
      uid,
      shopId,                          // required by Operator.fromJson
      displayName,
      email,
      role,
      // permissions must be a map (OperatorPermissions fields), not an array.
      // Defaults mirror OperatorPermissions() constructor â€” bhaiya gets full
      // permissions; beta/munshi get restricted defaults.
      permissions: {
        canEditInventory: true,
        canApproveDiscounts: role === 'bhaiya',
        canRecordUdhaar: role === 'bhaiya' || role === 'munshi',
        canDeleteOrders: role === 'bhaiya',
        canManageOperators: role === 'bhaiya',
      },
      joinedAt: FieldValue.serverTimestamp(),
      lastActiveAt: FieldValue.serverTimestamp(),
    });
  }

  console.log(`Done. Operator "${displayName}" (${role}) can now sign in to the shopkeeper app.`);

  // Set custom claims â€” merge with any existing claims so unrelated permissions
  // (e.g. yugmaAdmin, issued separately to platform engineers) are not revoked.
  // setCustomUserClaims() replaces the entire claim map; spread existing claims first.
  console.log(`Setting custom claim role="${role}" shopId="${shopId}" on uid=${uid}...`);
  const userRecord = await auth.getUser(uid);
  const existingClaims = userRecord.customClaims ?? {};
  await auth.setCustomUserClaims(uid, { ...existingClaims, role, shopId });
  console.log('Custom claim set. User must sign out and back in (or force token refresh) to pick it up.');
}

main().catch((e) => {
  console.error('Fatal:', e);
  process.exit(1);
});

