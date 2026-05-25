// =============================================================================
// seed_flagship.ts — Populate the fictional `aarav-living-furniture` demo shop.
//
// Seeds demo-ready customer catalog data:
// - 1 shop doc + 1 theme doc
// - 27 furniture SKUs, wardrobe-first with adjacent furniture breadth
// - 6 curated shortlists / room-set packages
//
// Image URLs use public demo-stock furniture/interior photos with no
// marketplace branding or third-party logos. Replace them with shop-owned
// photos before a real merchant launch.
//
// Run against dev:
//   GCLOUD_PROJECT=yugma-dukaan-dev \
//   GOOGLE_APPLICATION_CREDENTIALS=path/to/sa.json \
//   npm run seed:flagship
//
// Run against emulator:
//   GCLOUD_PROJECT=yugma-dukaan-dev \
//   FIRESTORE_EMULATOR_HOST=localhost:8080 \
//   FIREBASE_AUTH_EMULATOR_HOST=localhost:9099 \
//   npm run seed:flagship
// =============================================================================

import {
  applicationDefault,
  cert,
  initializeApp as initializeAdminApp,
  getApps,
} from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

import { seedShopDoc } from './lib/seed_shop_doc';

const PROJECT_ID = process.env.GCLOUD_PROJECT ?? 'yugma-dukaan-dev';
const USING_EMULATOR = !!process.env.FIRESTORE_EMULATOR_HOST;

if (getApps().length === 0) {
  if (USING_EMULATOR) {
    initializeAdminApp({ projectId: PROJECT_ID });
    console.log(`[seed:flagship] Emulator mode (${PROJECT_ID})`);
  } else {
    const saPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
    if (saPath && saPath.endsWith('.json')) {
      initializeAdminApp({
        credential: cert(saPath),
        projectId: PROJECT_ID,
      });
    } else {
      initializeAdminApp({
        credential: applicationDefault(),
        projectId: PROJECT_ID,
      });
    }
    console.log(`[seed:flagship] Production mode (${PROJECT_ID})`);
  }
}

const db = getFirestore();

const SHOP_ID = 'aarav-living-furniture';
const shopRef = db.collection('shops').doc(SHOP_ID);

function unsplashPhoto(photoId: string): string {
  return `https://images.unsplash.com/photo-${photoId}?auto=format&fit=crop&w=1200&q=80`;
}

const DEMO_IMAGE_URLS: Record<string, string> = {
  'Aarav Demo Steel Almirah 2 Door': unsplashPhoto(
    '1721738857382-47350f5cf448',
  ),
  'Interior Shelves Demo': unsplashPhoto('1662986788528-0851badbf423'),
  'Aarav Demo Mirror Wardrobe': unsplashPhoto('1718939045285-b67f9e9f9f8b'),
  'Mirror Wardrobe Interior Demo': unsplashPhoto(
    '1721738857382-47350f5cf448',
  ),
  'Aarav Demo Sliding Wardrobe': unsplashPhoto(
    '1721738857382-47350f5cf448',
  ),
  'Modular Wardrobe Finish Demo': unsplashPhoto(
    '1765434670017-c0d28ecde29a',
  ),
  'Aarav Demo Loft Wardrobe': unsplashPhoto('1718939045285-b67f9e9f9f8b'),
  'Loft Storage Demo': unsplashPhoto('1721738857382-47350f5cf448'),
  'Aarav Demo Sheesham Wardrobe': unsplashPhoto(
    '1775595224321-1d6290c0af02',
  ),
  'Wood Grain Demo': unsplashPhoto('1758072328635-586f3c121af2'),
  'Aarav Demo Kids Wardrobe': unsplashPhoto('1505693416388-ac5ce068fe85'),
  'Compact Wardrobe Demo': unsplashPhoto('1662986788528-0851badbf423'),
  'Aarav Demo Budget Almirah': unsplashPhoto('1721738857382-47350f5cf448'),
  'Single Door Storage Demo': unsplashPhoto('1662986788528-0851badbf423'),
  'Aarav Demo Wedding Wardrobe': unsplashPhoto(
    '1775595224321-1d6290c0af02',
  ),
  'Trousseau Storage Demo': unsplashPhoto('1718939045285-b67f9e9f9f8b'),
  'Aarav Demo Queen Storage Bed': unsplashPhoto(
    '1758072328635-586f3c121af2',
  ),
  'Bedroom Storage Demo': unsplashPhoto('1721738857382-47350f5cf448'),
  'Aarav Demo King Bed': unsplashPhoto('1765434670017-c0d28ecde29a'),
  'Premium Bed Storage Demo': unsplashPhoto('1758072328635-586f3c121af2'),
  'Hydraulic Storage Demo': unsplashPhoto('1505693416388-ac5ce068fe85'),
  'Aarav Demo Sheesham Bed': unsplashPhoto('1775595224321-1d6290c0af02'),
  'Box Storage Bed Demo': unsplashPhoto('1758072328635-586f3c121af2'),
  'Aarav Demo Storage Divan': unsplashPhoto('1679558879563-335ee6932106'),
  'Budget Divan Demo': unsplashPhoto('1524758631624-e2822e304c36'),
  'Aarav Demo L Shape Sofa': unsplashPhoto('1757792859308-b8d2115a0010'),
  'Living Room Sofa Demo': unsplashPhoto('1493663284031-b7e3aefcae8e'),
  'Aarav Demo 3 Seater Sofa': unsplashPhoto('1555041469-a586c61ea9bc'),
  'Sofa Fabric Demo': unsplashPhoto('1757792859308-b8d2115a0010'),
  'Aarav Demo Sofa Bed': unsplashPhoto('1679558879563-335ee6932106'),
  'Convertible Sofa Demo': unsplashPhoto('1555041469-a586c61ea9bc'),
  'Aarav Demo LED Dressing Table': unsplashPhoto(
    '1773867567907-ed7c4dc4197f',
  ),
  'Mirror Dressing Demo': unsplashPhoto('1718939045285-b67f9e9f9f8b'),
  'Aarav Demo Compact Dressing': unsplashPhoto(
    '1773867567907-ed7c4dc4197f',
  ),
  'Small Dressing Demo': unsplashPhoto('1718939045285-b67f9e9f9f8b'),
  'Aarav Demo Drawer Chest': unsplashPhoto('1721738857382-47350f5cf448'),
  'Bedroom Side Cabinets Demo': unsplashPhoto('1765434670017-c0d28ecde29a'),
  'Aarav Demo TV Unit': unsplashPhoto('1616046229478-9901c5536a45'),
  'Living Storage Demo': unsplashPhoto('1586023492125-27b2c045efd7'),
  'Aarav Demo Utility Cabinet': unsplashPhoto('1586023492125-27b2c045efd7'),
  'Home Utility Storage Demo': unsplashPhoto('1513694203232-719a280e022f'),
  'Aarav Demo Shoe Rack': unsplashPhoto('1513694203232-719a280e022f'),
  'Entry Storage Demo': unsplashPhoto('1586023492125-27b2c045efd7'),
  'Aarav Demo Shoe Bench': unsplashPhoto('1513694203232-719a280e022f'),
  'Entryway Bench Demo': unsplashPhoto('1586023492125-27b2c045efd7'),
  'Aarav Demo Bedside Pair': unsplashPhoto('1765434670017-c0d28ecde29a'),
  'Aarav Demo Wedding Bedroom Set': unsplashPhoto(
    '1765434670017-c0d28ecde29a',
  ),
  'Complete Bedroom Set Demo': unsplashPhoto(
    '1758072328635-586f3c121af2',
  ),
  'Aarav Demo New Home Package': unsplashPhoto('1757792859308-b8d2115a0010'),
  'Whole Home Furniture Demo': unsplashPhoto('1493663284031-b7e3aefcae8e'),
  'Aarav Demo Budget Storage Set': unsplashPhoto(
    '1721738857382-47350f5cf448',
  ),
  'Budget Furniture Package Demo': unsplashPhoto(
    '1679558879563-335ee6932106',
  ),
  'Aarav Demo Studio Package': unsplashPhoto('1524758631624-e2822e304c36'),
  'Compact Home Package Demo': unsplashPhoto('1616046229478-9901c5536a45'),
};

function demoImage(label: string, _color = '355E56'): string {
  const url = DEMO_IMAGE_URLS[label];
  if (!url) {
    throw new Error(`[seed:flagship] Missing demo image mapping for "${label}"`);
  }
  return url;
}

const SKU = {
  steelClassic2Door: 'sku-wardrobe-steel-classic-2door',
  steelMirror3Door: 'sku-wardrobe-steel-mirror-3door',
  modularSliding6Ft: 'sku-wardrobe-modular-sliding-6ft',
  modularLoft8Ft: 'sku-wardrobe-modular-loft-8ft',
  sheeshamPremium: 'sku-wardrobe-sheesham-premium',
  kidsCompact: 'sku-wardrobe-kids-compact',
  budgetSingle: 'sku-wardrobe-budget-single',
  weddingTrousseau: 'sku-wardrobe-wedding-trousseau',
  queenStorageBed: 'sku-bed-queen-storage',
  kingHydraulicBed: 'sku-bed-king-hydraulic',
  sheeshamBoxBed: 'sku-bed-sheesham-box',
  budgetDivan: 'sku-bed-budget-divan',
  sofaLShape: 'sku-sofa-l-shape',
  sofa3Seater: 'sku-sofa-3seater',
  sofaBed: 'sku-sofa-bed',
  dressingLed: 'sku-dressing-led-mirror',
  dressingCompact: 'sku-dressing-compact',
  chestDrawers: 'sku-storage-chest-drawers',
  tvUnit: 'sku-storage-tv-unit',
  utilityCabinet: 'sku-storage-utility-cabinet',
  shoeRack3Door: 'sku-shoe-rack-3door',
  shoeBench: 'sku-shoe-rack-bench',
  sideCabinetPair: 'sku-side-cabinet-pair',
  weddingBedroomSet: 'sku-roomset-wedding-bedroom',
  newHomePackage: 'sku-roomset-new-home',
  budgetStorageSet: 'sku-roomset-budget-storage',
  studioPackage: 'sku-roomset-studio-package',
} as const;

async function seedFlagship(): Promise<void> {
  console.log(`[seed:flagship] Seeding ${SHOP_ID}...`);

  const batch = db.batch();
  const now = new Date();

  seedShopDoc(batch, db, {
    shopId: SHOP_ID,
    brandName: 'Aarav Living Furniture',
    brandNameDevanagari: 'आरव लिविंग फर्नीचर',
    ownerUid: '',
    market: 'Vaishali Nagar, Jaipur',
    activeFromDay: new Date('2016-01-01'),
  });
  console.log('  + shop doc');

  batch.set(
    shopRef.collection('theme').doc('current'),
    {
      shopId: SHOP_ID,
      brandName: 'आरव लिविंग फर्नीचर',
      brandNameEnglish: 'Aarav Living Furniture',
      ownerName: 'आरव लिविंग टीम',
      taglineDevanagari: 'अलमारी से पूरे घर तक',
      taglineEnglish: 'Rooms styled for modern Indian homes.',
      primaryColorHex: '#355E56',
      primaryDeepColorHex: '#1F403A',
      secondaryColorHex: '#8A6A3E',
      accentColorHex: '#C69B4A',
      accentGlowColorHex: '#E7C66D',
      commitColorHex: '#8E3B46',
      backgroundColorHex: '#F7F4ED',
      surfaceColorHex: '#FFFFFF',
      textPrimaryColorHex: '#171B1A',
      textOnPrimaryColorHex: '#FFFFFF',
      fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
      fontFamilyDevanagariBody: 'Mukta',
      fontFamilyEnglishDisplay: 'Fraunces',
      fontFamilyEnglishBody: 'EB Garamond',
      shopkeeperFaceUrl: '',
      greetingVoiceNoteId: '',
      city: 'Jaipur',
      marketArea: 'Vaishali Nagar',
      establishedYear: 2016,
      whatsappNumberE164: '+919876543210',
      upiVpa: 'demo@oksbi',
      gstNumber: null,
      bankAccountNumber: null,
      bankIfsc: null,
      bankAccountHolderName: null,
      bankBranch: null,
      version: 2,
      updatedAt: now,
    },
    { merge: true },
  );
  console.log('  + theme/current');

  const skus = [
    {
      skuId: SKU.steelClassic2Door,
      name: 'Classic 2-Door Steel Wardrobe',
      nameDevanagari: 'क्लासिक 2-दरवाज़े स्टील अलमारी',
      description: 'रोज़मर्रा के कपड़ों और दस्तावेज़ों के लिए लॉकर, 4 शेल्फ़ और मैट पाउडर-कोटेड फिनिश।',
      category: 'steel_almirah',
      material: 'steel',
      dimensions: { heightCm: 195, widthCm: 90, depthCm: 51 },
      basePrice: 14990,
      negotiableDownTo: 13750,
      stockCount: 8,
      occasionTags: ['naya_ghar', 'replacement', 'budget'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Steel Almirah 2 Door', '355E56'),
        demoImage('Interior Shelves Demo', '1F403A'),
      ],
    },
    {
      skuId: SKU.steelMirror3Door,
      name: '3-Door Mirror Steel Wardrobe',
      nameDevanagari: '3-दरवाज़े आईना स्टील वॉर्डरोब',
      description: 'पूरे कद का आईना, अलग लॉकर और दो हैंगिंग सेक्शन। शादी और नए कमरे के लिए संतुलित विकल्प।',
      category: 'steel_almirah',
      material: 'steel',
      dimensions: { heightCm: 198, widthCm: 122, depthCm: 52 },
      basePrice: 23900,
      negotiableDownTo: 21800,
      stockCount: 5,
      occasionTags: ['shaadi', 'beti_ka_ghar', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Mirror Wardrobe', '8E3B46'),
        demoImage('Mirror Wardrobe Interior Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.modularSliding6Ft,
      name: '6 ft Modular Sliding Wardrobe',
      nameDevanagari: '6 फुट मॉड्यूलर स्लाइडिंग वॉर्डरोब',
      description: 'स्लाइडिंग दरवाज़े, लैमिनेट फिनिश और हैंगिंग-प्लस-शेल्फ़ लेआउट। छोटे बेडरूम में जगह बचाता है।',
      category: 'modular',
      material: 'ply_laminate',
      dimensions: { heightCm: 210, widthCm: 180, depthCm: 62 },
      basePrice: 38900,
      negotiableDownTo: 35800,
      stockCount: 3,
      occasionTags: ['naya_ghar', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Sliding Wardrobe', '1F403A'),
        demoImage('Modular Wardrobe Finish Demo', '8A6A3E'),
      ],
    },
    {
      skuId: SKU.modularLoft8Ft,
      name: '8 ft Wardrobe with Loft Storage',
      nameDevanagari: '8 फुट लॉफ्ट स्टोरेज वॉर्डरोब',
      description: 'ऊपर लॉफ्ट, बीच में हैंगिंग और नीचे ड्रॉअर। नए घर के मास्टर बेडरूम के लिए बड़ा स्टोरेज।',
      category: 'modular',
      material: 'ply_laminate',
      dimensions: { heightCm: 240, widthCm: 244, depthCm: 62 },
      basePrice: 57900,
      negotiableDownTo: 53500,
      stockCount: 2,
      occasionTags: ['naya_ghar', 'shaadi'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Loft Wardrobe', '355E56'),
        demoImage('Loft Storage Demo', 'C69B4A'),
      ],
    },
    {
      skuId: SKU.sheeshamPremium,
      name: 'Solid Sheesham 3-Door Wardrobe',
      nameDevanagari: 'शीशम 3-दरवाज़े प्रीमियम वॉर्डरोब',
      description: 'गर्म वुड पॉलिश, मजबूत फ्रेम और क्लासिक पैनल डोर। प्रीमियम बेडरूम सेट के साथ अच्छा लगेगा।',
      category: 'wooden_wardrobe',
      material: 'wood_sheesham',
      dimensions: { heightCm: 198, widthCm: 150, depthCm: 58 },
      basePrice: 64900,
      negotiableDownTo: 59800,
      stockCount: 2,
      occasionTags: ['shaadi', 'beti_ka_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Sheesham Wardrobe', '8A6A3E'),
        demoImage('Wood Grain Demo', '5B4636'),
      ],
    },
    {
      skuId: SKU.kidsCompact,
      name: 'Compact Wardrobe for Kids Room',
      nameDevanagari: 'किड्स रूम कॉम्पैक्ट वॉर्डरोब',
      description: 'छोटे कमरे के लिए कम ऊँचाई, खुले शेल्फ़ और आसान हैंडल। किराए के घरों में भी फिट।',
      category: 'modular',
      material: 'ply_laminate',
      dimensions: { heightCm: 165, widthCm: 90, depthCm: 48 },
      basePrice: 12900,
      negotiableDownTo: 11800,
      stockCount: 6,
      occasionTags: ['budget', 'naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Kids Wardrobe', '567C8D'),
        demoImage('Compact Wardrobe Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.budgetSingle,
      name: 'Single-Door Budget Steel Wardrobe',
      nameDevanagari: 'सिंगल-दरवाज़ा बजट स्टील अलमारी',
      description: 'एक व्यक्ति, किराए के कमरे या अतिरिक्त स्टोरेज के लिए मजबूत और किफ़ायती अलमारी।',
      category: 'steel_almirah',
      material: 'steel',
      dimensions: { heightCm: 170, widthCm: 61, depthCm: 46 },
      basePrice: 6990,
      negotiableDownTo: 6400,
      stockCount: 10,
      occasionTags: ['budget', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Budget Almirah', '556B2F'),
        demoImage('Single Door Storage Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.weddingTrousseau,
      name: 'Wedding Trousseau Wardrobe',
      nameDevanagari: 'वेडिंग ट्रूज़ो वॉर्डरोब',
      description: 'साड़ी, सूट और बेडिंग के लिए गहरी शेल्फ़, ज्वेलरी ड्रॉअर और फुल-लेंथ मिरर के साथ।',
      category: 'wooden_wardrobe',
      material: 'ply_laminate',
      dimensions: { heightCm: 213, widthCm: 183, depthCm: 60 },
      basePrice: 48900,
      negotiableDownTo: 45200,
      stockCount: 3,
      occasionTags: ['shaadi', 'beti_ka_ghar', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Wedding Wardrobe', '8E3B46'),
        demoImage('Trousseau Storage Demo', 'C69B4A'),
      ],
    },
    {
      skuId: SKU.queenStorageBed,
      name: 'Queen Hydraulic Storage Bed',
      nameDevanagari: 'क्वीन हाइड्रोलिक स्टोरेज बेड',
      description: 'बेड के नीचे बड़ा स्टोरेज, कुशन हेडबोर्ड और आसान हाइड्रोलिक लिफ्ट।',
      category: 'bed',
      material: 'ply_laminate',
      dimensions: { heightCm: 100, widthCm: 160, depthCm: 210 },
      basePrice: 32900,
      negotiableDownTo: 30500,
      stockCount: 4,
      occasionTags: ['naya_ghar', 'beti_ka_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Queen Storage Bed', '355E56'),
        demoImage('Hydraulic Storage Demo', '1F403A'),
      ],
    },
    {
      skuId: SKU.kingHydraulicBed,
      name: 'King Premium Hydraulic Bed',
      nameDevanagari: 'किंग प्रीमियम हाइड्रोलिक बेड',
      description: 'बड़ा बेड, सॉफ्ट हेडबोर्ड और बेडिंग रखने के लिए गहरा स्टोरेज। शादी के कमरे के लिए।',
      category: 'bed',
      material: 'ply_laminate',
      dimensions: { heightCm: 105, widthCm: 190, depthCm: 213 },
      basePrice: 42900,
      negotiableDownTo: 39800,
      stockCount: 3,
      occasionTags: ['shaadi', 'naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo King Bed', '8A6A3E'),
        demoImage('Premium Bed Storage Demo', '8E3B46'),
      ],
    },
    {
      skuId: SKU.sheeshamBoxBed,
      name: 'Sheesham Box Storage Bed',
      nameDevanagari: 'शीशम बॉक्स स्टोरेज बेड',
      description: 'ठोस शीशम फ्रेम, बॉक्स स्टोरेज और वार्म पॉलिश। लंबे समय के इस्तेमाल के लिए।',
      category: 'bed',
      material: 'wood_sheesham',
      dimensions: { heightCm: 95, widthCm: 160, depthCm: 208 },
      basePrice: 55900,
      negotiableDownTo: 51500,
      stockCount: 2,
      occasionTags: ['shaadi', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Sheesham Bed', '5B4636'),
        demoImage('Box Storage Bed Demo', '8A6A3E'),
      ],
    },
    {
      skuId: SKU.budgetDivan,
      name: 'Budget Divan with Storage',
      nameDevanagari: 'बजट स्टोरेज दीवान',
      description: 'गेस्ट रूम, स्टूडियो या बच्चों के कमरे के लिए बैठने और सोने दोनों का उपयोग।',
      category: 'bed',
      material: 'ply_laminate',
      dimensions: { heightCm: 45, widthCm: 90, depthCm: 190 },
      basePrice: 11900,
      negotiableDownTo: 10800,
      stockCount: 6,
      occasionTags: ['budget'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Storage Divan', '567C8D'),
        demoImage('Budget Divan Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.sofaLShape,
      name: 'L-Shape Family Sofa',
      nameDevanagari: 'L-शेप फैमिली सोफा',
      description: 'बड़े लिविंग रूम के लिए 5-सीटर कॉर्नर सोफा, साफ़ लाइनें और मजबूत फ्रेम।',
      category: 'sofa',
      material: 'ply_laminate',
      dimensions: { heightCm: 86, widthCm: 260, depthCm: 180 },
      basePrice: 45900,
      negotiableDownTo: 42500,
      stockCount: 2,
      occasionTags: ['naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo L Shape Sofa', '355E56'),
        demoImage('Living Room Sofa Demo', '1F403A'),
      ],
    },
    {
      skuId: SKU.sofa3Seater,
      name: 'Premium 3-Seater Sofa',
      nameDevanagari: 'प्रीमियम 3-सीटर सोफा',
      description: 'कॉम्पैक्ट लिविंग रूम के लिए नरम सीट, साफ़ सिलाई और न्यूट्रल फैब्रिक।',
      category: 'sofa',
      material: 'ply_laminate',
      dimensions: { heightCm: 84, widthCm: 198, depthCm: 88 },
      basePrice: 27900,
      negotiableDownTo: 25800,
      stockCount: 4,
      occasionTags: ['shaadi', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo 3 Seater Sofa', '8E3B46'),
        demoImage('Sofa Fabric Demo', '8A6A3E'),
      ],
    },
    {
      skuId: SKU.sofaBed,
      name: 'Sofa Bed for Guest Room',
      nameDevanagari: 'गेस्ट रूम सोफा बेड',
      description: 'दिन में सोफा, रात में बेड। छोटे घर और स्टूडियो फ्लैट के लिए उपयोगी।',
      category: 'sofa',
      material: 'ply_laminate',
      dimensions: { heightCm: 82, widthCm: 190, depthCm: 96 },
      basePrice: 21900,
      negotiableDownTo: 20200,
      stockCount: 3,
      occasionTags: ['budget', 'naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Sofa Bed', '567C8D'),
        demoImage('Convertible Sofa Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.dressingLed,
      name: 'LED Mirror Dressing Table',
      nameDevanagari: 'LED मिरर ड्रेसिंग टेबल',
      description: 'लाइट वाला मिरर, कॉस्मेटिक ड्रॉअर और साइड शेल्फ़। वेडिंग बेडरूम सेट में खूब पसंद।',
      category: 'dressing',
      material: 'ply_laminate',
      dimensions: { heightCm: 178, widthCm: 92, depthCm: 42 },
      basePrice: 16900,
      negotiableDownTo: 15500,
      stockCount: 5,
      occasionTags: ['shaadi', 'beti_ka_ghar', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo LED Dressing Table', 'C69B4A'),
        demoImage('Mirror Dressing Demo', '8E3B46'),
      ],
    },
    {
      skuId: SKU.dressingCompact,
      name: 'Compact Dressing Table',
      nameDevanagari: 'कॉम्पैक्ट ड्रेसिंग टेबल',
      description: 'छोटे बेडरूम के लिए मिरर, दो ड्रॉअर और खुली शेल्फ़ के साथ हल्का डिज़ाइन।',
      category: 'dressing',
      material: 'ply_laminate',
      dimensions: { heightCm: 165, widthCm: 70, depthCm: 38 },
      basePrice: 8900,
      negotiableDownTo: 8200,
      stockCount: 7,
      occasionTags: ['budget', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Compact Dressing', '567C8D'),
        demoImage('Small Dressing Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.chestDrawers,
      name: 'Five-Drawer Storage Chest',
      nameDevanagari: '5-ड्रॉअर स्टोरेज चेस्ट',
      description: 'कपड़े, दस्तावेज़ और छोटे सामान अलग रखने के लिए बेडरूम स्टोरेज।',
      category: 'storage',
      material: 'ply_laminate',
      dimensions: { heightCm: 110, widthCm: 80, depthCm: 45 },
      basePrice: 10900,
      negotiableDownTo: 9900,
      stockCount: 6,
      occasionTags: ['ladies', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Drawer Chest', '8A6A3E'),
        demoImage('Bedroom Storage Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.tvUnit,
      name: 'Living Room TV Unit',
      nameDevanagari: 'लिविंग रूम TV यूनिट',
      description: 'टीवी, सेट-टॉप बॉक्स और डेकोर के लिए साफ़ वायर मैनेजमेंट वाला यूनिट।',
      category: 'storage',
      material: 'ply_laminate',
      dimensions: { heightCm: 55, widthCm: 180, depthCm: 40 },
      basePrice: 18900,
      negotiableDownTo: 17400,
      stockCount: 4,
      occasionTags: ['naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo TV Unit', '1F403A'),
        demoImage('Living Storage Demo', '8A6A3E'),
      ],
    },
    {
      skuId: SKU.utilityCabinet,
      name: 'Utility Storage Cabinet',
      nameDevanagari: 'यूटिलिटी स्टोरेज कैबिनेट',
      description: 'रसोई, बालकनी या स्टोर रूम के लिए बंद शेल्फ़ और साफ़-सुथरा स्टोरेज।',
      category: 'storage',
      material: 'steel',
      dimensions: { heightCm: 150, widthCm: 75, depthCm: 40 },
      basePrice: 9900,
      negotiableDownTo: 9100,
      stockCount: 8,
      occasionTags: ['replacement', 'budget'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Utility Cabinet', '556B2F'),
        demoImage('Home Utility Storage Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.shoeRack3Door,
      name: 'Three-Door Shoe Rack',
      nameDevanagari: '3-दरवाज़े जूता रैक',
      description: 'एंट्रीवे के लिए बंद जूता स्टोरेज, वेंटिलेशन स्लॉट और ऊपर बैठने/रखने की जगह।',
      category: 'shoe_rack',
      material: 'ply_laminate',
      dimensions: { heightCm: 105, widthCm: 90, depthCm: 34 },
      basePrice: 6900,
      negotiableDownTo: 6300,
      stockCount: 8,
      occasionTags: ['budget', 'replacement'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Shoe Rack', '355E56'),
        demoImage('Entry Storage Demo', '567C8D'),
      ],
    },
    {
      skuId: SKU.shoeBench,
      name: 'Shoe Rack with Bench',
      nameDevanagari: 'बेंच वाला जूता रैक',
      description: 'नए घर के प्रवेश के लिए कुशन बेंच, खुला-और-बंद स्टोरेज और कॉम्पैक्ट चौड़ाई।',
      category: 'shoe_rack',
      material: 'ply_laminate',
      dimensions: { heightCm: 82, widthCm: 110, depthCm: 38 },
      basePrice: 8900,
      negotiableDownTo: 8200,
      stockCount: 5,
      occasionTags: ['naya_ghar', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Shoe Bench', '8A6A3E'),
        demoImage('Entryway Bench Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.sideCabinetPair,
      name: 'Pair of Bedside Cabinets',
      nameDevanagari: 'बेडसाइड कैबिनेट जोड़ी',
      description: 'दो साइड टेबल, ड्रॉअर और खुली शेल्फ़। बेडरूम सेट को पूरा करने के लिए।',
      category: 'side_cabinet',
      material: 'ply_laminate',
      dimensions: { heightCm: 55, widthCm: 45, depthCm: 40 },
      basePrice: 7900,
      negotiableDownTo: 7200,
      stockCount: 6,
      occasionTags: ['shaadi', 'ladies'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Bedside Pair', 'C69B4A'),
        demoImage('Bedroom Side Cabinets Demo', '8A6A3E'),
      ],
    },
    {
      skuId: SKU.weddingBedroomSet,
      name: 'Wedding Bedroom Set',
      nameDevanagari: 'वेडिंग बेडरूम सेट',
      description: 'किंग बेड, ट्रूज़ो वॉर्डरोब, ड्रेसिंग टेबल और दो बेडसाइड कैबिनेट का पूरा सेट।',
      category: 'room_set',
      material: 'ply_laminate',
      dimensions: { heightCm: 240, widthCm: 360, depthCm: 240 },
      basePrice: 114900,
      negotiableDownTo: 106000,
      stockCount: 2,
      occasionTags: ['shaadi', 'beti_ka_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Wedding Bedroom Set', '8E3B46'),
        demoImage('Complete Bedroom Set Demo', 'C69B4A'),
      ],
    },
    {
      skuId: SKU.newHomePackage,
      name: 'New Home Starter Package',
      nameDevanagari: 'नया घर स्टार्टर पैकेज',
      description: 'वॉर्डरोब, क्वीन बेड, TV यूनिट, सोफा और जूता बेंच — नए फ्लैट के लिए शुरुआती सेट।',
      category: 'room_set',
      material: 'ply_laminate',
      dimensions: { heightCm: 240, widthCm: 420, depthCm: 260 },
      basePrice: 139900,
      negotiableDownTo: 129000,
      stockCount: 2,
      occasionTags: ['naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo New Home Package', '355E56'),
        demoImage('Whole Home Furniture Demo', '1F403A'),
      ],
    },
    {
      skuId: SKU.budgetStorageSet,
      name: 'Budget Storage Set',
      nameDevanagari: 'बजट स्टोरेज सेट',
      description: 'सिंगल अलमारी, कॉम्पैक्ट ड्रेसिंग, जूता रैक और यूटिलिटी कैबिनेट का किफ़ायती सेट।',
      category: 'room_set',
      material: 'ply_laminate',
      dimensions: { heightCm: 195, widthCm: 260, depthCm: 90 },
      basePrice: 32900,
      negotiableDownTo: 30500,
      stockCount: 3,
      occasionTags: ['budget'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Budget Storage Set', '556B2F'),
        demoImage('Budget Furniture Package Demo', '355E56'),
      ],
    },
    {
      skuId: SKU.studioPackage,
      name: 'Studio Apartment Package',
      nameDevanagari: 'स्टूडियो अपार्टमेंट पैकेज',
      description: 'कॉम्पैक्ट वॉर्डरोब, सोफा बेड, दीवान और जूता रैक — छोटे घर के लिए स्मार्ट सेट।',
      category: 'room_set',
      material: 'ply_laminate',
      dimensions: { heightCm: 210, widthCm: 300, depthCm: 220 },
      basePrice: 58900,
      negotiableDownTo: 54500,
      stockCount: 2,
      occasionTags: ['budget', 'naya_ghar'],
      fallbackPhotoUrls: [
        demoImage('Aarav Demo Studio Package', '567C8D'),
        demoImage('Compact Home Package Demo', '355E56'),
      ],
    },
  ];

  for (const sku of skus) {
    batch.set(
      shopRef.collection('inventory').doc(sku.skuId),
      {
        skuId: sku.skuId,
        shopId: SHOP_ID,
        name: sku.name,
        nameDevanagari: sku.nameDevanagari,
        description: sku.description,
        category: sku.category,
        material: sku.material,
        dimensions: sku.dimensions,
        basePrice: sku.basePrice,
        negotiableDownTo: sku.negotiableDownTo,
        inStock: true,
        stockCount: sku.stockCount,
        isActive: true,
        occasionTags: sku.occasionTags,
        goldenHourPhotoIds: [],
        fallbackPhotoUrls: sku.fallbackPhotoUrls,
        voiceNoteIds: [],
        createdAt: now,
        updatedAt: now,
      },
      { merge: true },
    );
  }
  console.log(`  + ${skus.length} inventory SKUs`);

  const shortlists = [
    {
      id: 'shaadi',
      occasion: 'shaadi',
      titleDevanagari: 'वेडिंग बेडरूम सेट',
      titleEnglish: 'Wedding bedroom sets',
      description: 'शादी के कमरे के लिए वॉर्डरोब, बेड, ड्रेसिंग और सोफा विकल्प।',
      skuIdsInOrder: [
        SKU.weddingBedroomSet,
        SKU.weddingTrousseau,
        SKU.kingHydraulicBed,
        SKU.dressingLed,
        SKU.sofa3Seater,
        SKU.sideCabinetPair,
      ],
    },
    {
      id: 'naya_ghar',
      occasion: 'naya_ghar',
      titleDevanagari: 'नया घर पैकेज',
      titleEnglish: 'New home packages',
      description: 'नए फ्लैट या घर के लिए ज़रूरी फर्नीचर एक जगह।',
      skuIdsInOrder: [
        SKU.newHomePackage,
        SKU.modularLoft8Ft,
        SKU.queenStorageBed,
        SKU.sofaLShape,
        SKU.tvUnit,
        SKU.shoeBench,
      ],
    },
    {
      id: 'beti_ka_ghar',
      occasion: 'beti_ka_ghar',
      titleDevanagari: 'बेटी का नया घर',
      titleEnglish: "Daughter's new home",
      description: 'स्टोरेज, ड्रेसिंग और बेडरूम की पूरी तैयारी।',
      skuIdsInOrder: [
        SKU.weddingBedroomSet,
        SKU.steelMirror3Door,
        SKU.queenStorageBed,
        SKU.dressingLed,
        SKU.shoeRack3Door,
        SKU.chestDrawers,
      ],
    },
    {
      id: 'replacement',
      occasion: 'replacement',
      titleDevanagari: 'अपग्रेड और रिप्लेस',
      titleEnglish: 'Replace and upgrade',
      description: 'पुराने सामान की जगह साफ़, टिकाऊ और आधुनिक विकल्प।',
      skuIdsInOrder: [
        SKU.modularSliding6Ft,
        SKU.steelClassic2Door,
        SKU.sofa3Seater,
        SKU.utilityCabinet,
        SKU.shoeRack3Door,
        SKU.sheeshamBoxBed,
      ],
    },
    {
      id: 'budget',
      occasion: 'budget',
      titleDevanagari: 'बजट स्टोरेज सेट',
      titleEnglish: 'Budget storage sets',
      description: 'किराए के घर, स्टूडियो और पहले सेटअप के लिए समझदार विकल्प।',
      skuIdsInOrder: [
        SKU.budgetStorageSet,
        SKU.budgetSingle,
        SKU.budgetDivan,
        SKU.dressingCompact,
        SKU.shoeRack3Door,
        SKU.kidsCompact,
      ],
    },
    {
      id: 'ladies',
      occasion: 'ladies',
      titleDevanagari: 'ड्रेसिंग और वैनिटी',
      titleEnglish: 'Dressing and vanity picks',
      description: 'आईना, ड्रॉअर, कॉम्पैक्ट स्टोरेज और साफ़ बेडरूम लेआउट।',
      skuIdsInOrder: [
        SKU.dressingLed,
        SKU.steelMirror3Door,
        SKU.weddingTrousseau,
        SKU.dressingCompact,
        SKU.chestDrawers,
        SKU.shoeBench,
      ],
    },
  ];

  for (const sl of shortlists) {
    batch.set(
      shopRef.collection('curatedShortlists').doc(sl.id),
      {
        shortlistId: sl.id,
        shopId: SHOP_ID,
        occasion: sl.occasion,
        titleDevanagari: sl.titleDevanagari,
        titleEnglish: sl.titleEnglish,
        description: sl.description,
        skuIdsInOrder: sl.skuIdsInOrder,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      },
      { merge: true },
    );
  }
  console.log(`  + ${shortlists.length} curated shortlists`);

  await batch.commit();
  console.log(
    `[seed:flagship] Done. ${SHOP_ID} seeded with 1 shop + 1 theme + ${skus.length} SKUs + ${shortlists.length} shortlists.`,
  );
}

seedFlagship().catch((err) => {
  console.error('[seed:flagship] FAILED:', err);
  process.exit(1);
});
