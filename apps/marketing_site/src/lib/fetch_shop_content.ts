// =============================================================================
// fetch_shop_content.ts — Build-time Firestore content fetch (M5.3 + M5.5).
//
// Per ADR-011 + SAD §10 Q4: this runs during `astro build`, NOT in the
// browser. Output is baked into static HTML. Zero runtime Firestore reads.
//
// Security: uses Firebase admin SDK with a READ-ONLY service account scoped to:
//   - shops/{shopId}/theme/current
//   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
//   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
//
// Credential: FIREBASE_MARKETING_READONLY_SA_JSON env var (GitHub Actions
// secret). Local dev falls back to hardcoded flagship shop data — no
// credentials needed for `astro dev`.
//
// Adapted from: _bmad-output/planning-artifacts/frontend-design-bundle/
//               marketing-site/fetch_shop_content.ts
// =============================================================================

// ─── Types matching ShopThemeTokens schema ───

export interface ShopContent {
  shopId: string;
  brandName: string;
  brandNameEnglish: string;
  ownerName: string;
  taglineDevanagari: string;
  taglineEnglish: string;
  city: string;
  marketArea: string;
  establishedYear: number;
  whatsappNumberE164: string;
  upiVpa: string;
  gstNumber: string | null;
  shopkeeperFaceUrl: string;
  greetingVoiceNoteUrl: string;
  curatedPreview: SkuPreview[];
  primaryColor: string;
  accentColor: string;
}

export interface SkuPreview {
  skuId: string;
  nameDevanagari: string;
  nameEnglish: string;
  priceInr: number;
  thumbnailUrl: string;
}

// ─── Hardcoded fallback for local dev (no Firebase creds) ───

const FALLBACK_SHOP: ShopContent = {
  shopId: 'sunil-trading-company',
  brandName: 'सुनील ट्रेडिंग कंपनी',
  brandNameEnglish: 'Sunil Trading Company',
  ownerName: 'सुनील भैया',
  taglineDevanagari: 'हैरिंगटनगंज, अयोध्या की भरोसेमंद अलमारी दुकान',
  taglineEnglish: 'The trusted almirah shop in Harringtonganj, Ayodhya',
  city: 'अयोध्या',
  marketArea: 'हैरिंगटनगंज बाज़ार',
  establishedYear: 2003,
  whatsappNumberE164: '+919876543210',
  upiVpa: 'sunil@oksbi',
  gstNumber: 'GST: 09AXXXX1234X1ZX',
  shopkeeperFaceUrl: '',
  greetingVoiceNoteUrl: '',
  curatedPreview: [
    {
      skuId: 'godrej-slimline-2door-locker',
      nameDevanagari: 'गोदरेज स्लिमलाइन 2 दरवाज़े लॉकर वाली',
      nameEnglish: 'Godrej Slimline 2-Door with Locker',
      priceInr: 24190,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
    },
    {
      skuId: 'godrej-interio-aceline-6door',
      nameDevanagari: 'गोदरेज एलाइन 6 दरवाज़े प्रीमियम',
      nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
      priceInr: 35999,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
    },
    {
      skuId: 'godrej-slimline-3door-mirror',
      nameDevanagari: 'गोदरेज 3 दरवाज़े आईना वाली अलमारी',
      nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
      priceInr: 29990,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
    },
    {
      skuId: 'godrej-storease-2door-compact',
      nameDevanagari: 'गोदरेज स्टोरईज़ 2 दरवाज़े कॉम्पैक्ट',
      nameEnglish: 'Godrej StorEase 2-Door Compact',
      priceInr: 12790,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
    },
    {
      skuId: 'budget-single-door-steel',
      nameDevanagari: 'बजट सिंगल दरवाज़ा स्टील अलमारी',
      nameEnglish: 'Budget Single-Door Steel Almirah',
      priceInr: 5841,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
    },
    {
      skuId: 'godrej-heavy-duty-locker',
      nameDevanagari: 'गोदरेज हैवी ड्यूटी लॉकर अलमारी',
      nameEnglish: 'Godrej Storofix Heavy Duty Locker',
      priceInr: 10990,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
    },
  ],
  primaryColor: '#1B3A4B',
  accentColor: '#B8860B',
};

// ─── Main fetch function ───

/**
 * Fetches shop content from Firestore at build time. Falls back to hardcoded
 * data when credentials are unavailable (local dev, CI without secrets).
 *
 * M5.3 ACs:
 *   #1: Top 6 SKUs from most recent curated shortlist baked at build time
 *   #2: Each preview shows Golden Hour photo, Devanagari name, price
 *   #4: "पूरा कैटलॉग देखिए" CTA links into customer app
 */
export async function fetchShopContent(
  shopId: string,
): Promise<ShopContent> {
  const saJson = import.meta.env.FIREBASE_MARKETING_READONLY_SA_JSON
    ?? process.env.FIREBASE_MARKETING_READONLY_SA_JSON
    ?? '';

  if (!saJson) {
    console.warn(
      '[fetch_shop_content] No FIREBASE_MARKETING_READONLY_SA_JSON — using fallback data.',
    );
    return { ...FALLBACK_SHOP, shopId };
  }

  // Dynamic import to avoid bundling firebase-admin in the static output.
  // Astro tree-shakes server-only imports from the client bundle.
  const { initializeApp, cert, getApps } = await import('firebase-admin/app');
  const { getFirestore } = await import('firebase-admin/firestore');
  const { getStorage } = await import('firebase-admin/storage');

  // Initialize admin SDK once
  const serviceAccount = JSON.parse(saJson);
  const app =
    getApps().length > 0
      ? getApps()[0]
      : initializeApp({
          credential: cert(serviceAccount),
          storageBucket:
            import.meta.env.FIREBASE_STORAGE_BUCKET
            ?? process.env.FIREBASE_STORAGE_BUCKET
            ?? 'yugma-dukaan-dev.firebasestorage.app',
        });

  const db = getFirestore(app);
  const storage = getStorage(app);

  // 1. Fetch shop theme tokens
  const themeDoc = await db
    .collection('shops')
    .doc(shopId)
    .collection('theme')
    .doc('current')
    .get();

  if (!themeDoc.exists) {
    console.warn(
      `[fetch_shop_content] No theme at shops/${shopId}/theme/current — using fallback.`,
    );
    return { ...FALLBACK_SHOP, shopId };
  }

  const theme = themeDoc.data()!;

  // 2. Fetch greeting voice note signed URL (7-day expiry)
  let greetingVoiceNoteUrl = '';
  if (theme.greetingVoiceNoteId) {
    try {
      const voiceFile = storage
        .bucket()
        .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
      const [signedUrl] = await voiceFile.getSignedUrl({
        action: 'read',
        expires: Date.now() + 7 * 24 * 60 * 60 * 1000,
      });
      greetingVoiceNoteUrl = signedUrl;
    } catch (e) {
      console.warn(
        `[fetch_shop_content] Voice note unavailable for ${shopId}:`,
        e,
      );
    }
  }

  // 3. Fetch top curated shortlist for catalog preview (M5.3 AC #1)
  const curatedPreview: SkuPreview[] = [];

  try {
    const shortlistsSnap = await db
      .collection('shops')
      .doc(shopId)
      .collection('curatedShortlists')
      .where('isActive', '==', true)
      .where('occasion', '==', 'shaadi')
      .limit(1)
      .get();

    if (!shortlistsSnap.empty) {
      const shortlist = shortlistsSnap.docs[0].data();
      const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);

      for (const skuId of skuIds) {
        const skuDoc = await db
          .collection('shops')
          .doc(shopId)
          .collection('inventory')
          .doc(skuId)
          .get();

        if (skuDoc.exists) {
          const sku = skuDoc.data()!;
          curatedPreview.push({
            skuId,
            nameDevanagari: sku.nameDevanagari ?? sku.name ?? '',
            nameEnglish: sku.nameEnglish ?? sku.name ?? '',
            priceInr: sku.basePrice ?? 0,
            thumbnailUrl: sku.fallbackPhotoUrls?.[0] ?? '',
          });
        }
      }
    }
  } catch (e) {
    console.warn(
      `[fetch_shop_content] Shortlist fetch failed for ${shopId}:`,
      e,
    );
  }

  // M5.3 Edge #1: No curated shortlist → empty array (template shows "जल्द ही")

  return {
    shopId: theme.shopId ?? shopId,
    brandName: theme.brandName ?? FALLBACK_SHOP.brandName,
    brandNameEnglish: theme.brandNameEnglish ?? FALLBACK_SHOP.brandNameEnglish,
    ownerName: theme.ownerName ?? FALLBACK_SHOP.ownerName,
    taglineDevanagari:
      theme.taglineDevanagari ?? FALLBACK_SHOP.taglineDevanagari,
    taglineEnglish: theme.taglineEnglish ?? FALLBACK_SHOP.taglineEnglish,
    city: theme.city ?? FALLBACK_SHOP.city,
    marketArea: theme.marketArea ?? FALLBACK_SHOP.marketArea,
    establishedYear: theme.establishedYear ?? FALLBACK_SHOP.establishedYear,
    whatsappNumberE164:
      theme.whatsappNumberE164 ?? FALLBACK_SHOP.whatsappNumberE164,
    upiVpa: theme.upiVpa ?? FALLBACK_SHOP.upiVpa,
    gstNumber: theme.gstNumber ?? null,
    shopkeeperFaceUrl: theme.shopkeeperFaceUrl ?? '',
    greetingVoiceNoteUrl,
    curatedPreview,
    primaryColor: theme.primaryColorHex ?? FALLBACK_SHOP.primaryColor,
    accentColor: theme.accentColorHex ?? FALLBACK_SHOP.accentColor,
  };
}
