// =============================================================================
// re-provision-operator.ts
//
// Run AFTER the shopkeeper's first Google Sign-In to set their claims.
//
// Usage (from project root):
//   cd tools && npx ts-node src/re-provision-operator.ts \
//     --project yugma-dukaan-prod \
//     --email anshutiwari183@gmail.com \
//     --shop aarav-living-furniture \
//     --role bhaiya
//
// What it does:
//   1. Looks up the Firebase Auth user by email (Google-provider UID)
//   2. Issues custom claims: {shopId, role}
//   3. Updates the /shops/{shop}/operators/{uid} doc with the real UID
//
// Run after the operator signs in with Google for the first time.
// The app will show "access being set up" until this script completes
// and the operator refreshes their token (~1 min).
// =============================================================================

import * as admin from 'firebase-admin';

const PROJECT = process.env.FIREBASE_PROJECT || 'yugma-dukaan-prod';
const EMAIL = process.env.OPERATOR_EMAIL || 'anshutiwari183@gmail.com';
const SHOP = process.env.SHOP_SLUG || 'aarav-living-furniture';
const ROLE = (process.env.OPERATOR_ROLE as 'bhaiya' | 'beta' | 'munshi') || 'bhaiya';

admin.initializeApp({ projectId: PROJECT });
const db = admin.firestore();

async function run() {
  console.log(`\n🔍 Looking up ${EMAIL} on ${PROJECT}...`);
  const user = await admin.auth().getUserByEmail(EMAIL);
  const uid = user.uid;
  console.log(`   UID: ${uid}`);
  console.log(`   Providers: ${user.providerData.map((p) => p.providerId).join(', ')}`);

  console.log(`\n🔐 Setting custom claims: {shopId: '${SHOP}', role: '${ROLE}'}...`);
  await admin.auth().setCustomUserClaims(uid, { shopId: SHOP, role: ROLE });
  console.log('   Claims set ✓');

  console.log(`\n📝 Upserting operator doc /shops/${SHOP}/operators/${uid}...`);
  await db
    .collection('shops')
    .doc(SHOP)
    .collection('operators')
    .doc(uid)
    .set(
      {
        uid,
        shopId: SHOP,
        email: EMAIL,
        displayName: user.displayName ?? user.email ?? EMAIL,
        role: ROLE,
        joinedAt: admin.firestore.FieldValue.serverTimestamp(),
        googleProviderId: user.providerData.find((p) => p.providerId === 'google.com')?.uid ?? null,
      },
      { merge: true },
    );
  console.log('   Operator doc upserted ✓');

  console.log('\n✅ DONE. Token refresh will apply within ~1 minute.');
  console.log('   Ask the operator to sign out and sign in again if needed.');
  process.exit(0);
}

run().catch((err) => {
  console.error('\n❌ Failed:', err.message || err);
  process.exit(1);
});
