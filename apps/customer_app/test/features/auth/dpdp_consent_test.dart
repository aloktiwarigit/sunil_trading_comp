// =============================================================================
// DPDP consent gate Ã¢â‚¬â€ pump-the-commit-screen test (Phase A5).
//
// Per the A5 brief, this exercises the consent gate end-to-end:
//   1. Bottom sheet appears when commit is tapped without prior consent
//   2. Tapping "Ã Â¤Â¸Ã Â¤Â¹Ã Â¤Â®Ã Â¤Â¤ Ã Â¤Â¹Ã Â¥â€šÃ Â¤â€š, Ã Â¤â€ Ã Â¤â€”Ã Â¥â€¡ Ã Â¤Â¬Ã Â¤Â¢Ã Â¤Â¼Ã Â¥â€¡Ã Â¤â€š" writes a consent doc + advances the
//      flow to the contact-phone stage
//   3. Tapping "Ã Â¤Â¸Ã Â¤Â¿Ã Â¤Â°Ã Â¥ÂÃ Â¤Â«Ã Â¤Â¼ Ã Â¤Â¦Ã Â¥â€¡Ã Â¤â€“Ã Â¥â€¡Ã Â¤â€š" suppresses phone collection Ã¢â‚¬â€ flow stays idle
//
// Implementation note: the A5 brief asked for `integration_test/` and a
// Firebase emulator. Customer_app has no integration_test driver wired up
// (no `flutter drive` infra, no emulator config in CI), and putting a
// widget test under integration_test/ forces Flutter to look for a device.
// Filed under test/features/auth/ to match the existing pattern (see
// payment_controller_test.dart). The fake_cloud_firestore exercises the
// repo contract end-to-end; the cross-tenant integrity test (Part D)
// covers the rule layer separately.
//
// Run with: cd apps/customer_app && flutter test test/features/auth/dpdp_consent_test.dart
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/features/auth/consent_repo.dart';
import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
import 'package:customer_app/features/project/commit_screen.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';

const _shopId = 'aarav-living-furniture';
const _customerUid = 'cust-test-uid';
const _projectId = 'project-test-id';
const _dpdpAcceptCta = 'सहमत हूं, आगे बढ़ें';
const _dpdpViewOnlyCta = 'सिर्फ़ देखें';
const _dpdpPhoneRequiredSnack = 'फ़ोन नंबर चाहिए ख़रीदारी के लिए';

void main() {
  // Bind the Flutter test instance binding so MediaQuery has a useful size.
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore firestore;
  late _StubAuthProvider authProvider;
  late AppStringsHi strings;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    authProvider = _StubAuthProvider(
      const AppUser(
        uid: _customerUid,
        tier: AuthTier.anonymous,
        isAnonymous: true,
        isPhoneVerified: false,
      ),
    );
    strings = const AppStringsHi();

    // Seed a draft project so DraftController.build returns a non-empty
    // draft and the order-summary commit button renders.
    await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('projects')
        .doc(_projectId)
        .set({
      'projectId': _projectId,
      'shopId': _shopId,
      'customerId': _customerUid,
      'customerUid': _customerUid,
      'state': 'draft',
      'totalAmount': 18000,
      'amountReceivedByShop': 0,
      'lineItems': <Map<String, dynamic>>[
        {
          'lineItemId': 'li-1',
          'skuId': 'sku-1',
          'skuName': 'अलमारी',
          'quantity': 1,
          'unitPriceInr': 18000,
        },
      ],
      'createdAt': Timestamp.fromDate(DateTime(2026, 5, 1)),
    });
  });

  Future<void> pumpCommitScreen(WidgetTester tester) async {
    // Use a fixed surface size so the bottom sheet has room to render
    // its 60% max-height constraint.
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopIdProviderProvider
              .overrideWithValue(const ShopIdProvider(_shopId)),
          authProviderInstanceProvider.overrideWithValue(authProvider),
          consentRepoProvider.overrideWithValue(
            ConsentRepo(
              firestore: firestore,
              shopIdProvider: const ShopIdProvider(_shopId),
            ),
          ),
          // Stub the draft controller Ã¢â‚¬â€ the production version reads
          // FirebaseFirestore.instance directly which is unconfigured in
          // tests. We just need a non-empty draft so the order-summary
          // commit button renders.
          draftControllerProvider.overrideWith(_StubDraftController.new),
        ],
        child: MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            extensions: [
              YugmaThemeExtension.fromTokens(
                ShopThemeTokens.demoShopDefault(),
              ),
            ],
          ),
          home: CommitScreen(
            projectId: _projectId,
            strings: strings,
          ),
        ),
      ),
    );
    // Let DraftController.build resolve its async query against the fake.
    await tester.pumpAndSettle();
  }

  testWidgets(
      'commit tap shows DPDP sheet when no prior consent Ã¢â‚¬â€ accept records doc',
      (tester) async {
    await pumpCommitScreen(tester);

    // Order summary visible Ã¢â‚¬â€ the oxblood commit button reads "Ã Â¤â€˜Ã Â¤Â°Ã Â¥ÂÃ Â¤Â¡Ã Â¤Â° Ã Â¤ÂªÃ Â¤â€¢Ã Â¥ÂÃ Â¤â€¢Ã Â¤Â¾ Ã Â¤â€¢Ã Â¥â‚¬Ã Â¤Å“Ã Â¤Â¿Ã Â¤Â".
    // The same string is also the AppBar title, so we look for the button widget directly.
    expect(
      find.widgetWithText(ElevatedButton, strings.commitButtonPakka),
      findsOneWidget,
    );

    await tester
        .tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();

    // Sheet primary CTA is visible.
    expect(find.text(_dpdpAcceptCta), findsOneWidget);
    expect(find.text(_dpdpViewOnlyCta), findsOneWidget);

    await tester.tap(find.text(_dpdpAcceptCta));
    await tester.pumpAndSettle();

    // Consent log doc was written under the customer.
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, hasLength(1));
    final stored = consentDocs.docs.first.data();
    expect(stored['version'], kDpdpConsentNoticeVersion);
    expect(stored['locale'], 'hi');
    expect(stored['noticeHash'], isA<String>());
    expect((stored['noticeHash'] as String).length, 64); // sha256 hex

    // After accept, the controller advances to contact-phone entry.
    expect(find.text(strings.contactPhonePromptBhaiyaNeedsIt), findsOneWidget);
  });

  testWidgets(
      'commit tap shows DPDP sheet when no prior consent Ã¢â‚¬â€ decline blocks phone capture',
      (tester) async {
    await pumpCommitScreen(tester);

    await tester
        .tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();
    expect(find.text(_dpdpViewOnlyCta), findsOneWidget);

    await tester.tap(find.text(_dpdpViewOnlyCta));
    await tester.pumpAndSettle();

    // Snackbar surfaced.
    expect(find.text(_dpdpPhoneRequiredSnack), findsOneWidget);

    // No consent doc written.
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, isEmpty);

    // No phone collection was started Ã¢â‚¬â€ phone-prompt copy is NOT visible; the
    // order-summary commit button is still showing.
    expect(find.text(strings.contactPhonePromptBhaiyaNeedsIt), findsNothing);
    expect(find.text(strings.commitButtonPakka), findsWidgets);

    // Anonymous tier preserved.
    expect(authProvider.requestedPhoneVerification, isFalse);
    expect(authProvider.currentUser?.isAnonymous, isTrue);
  });

  testWidgets(
      'commit tap skips DPDP sheet when prior consent exists in Firestore',
      (tester) async {
    // Pre-seed a consent record from a prior session.
    await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .add({
      'version': kDpdpConsentNoticeVersion,
      'noticeHash': 'a' * 64,
      'locale': 'hi',
      'consentedAt': Timestamp.fromDate(DateTime(2026, 4, 30)),
    });

    await pumpCommitScreen(tester);
    await tester
        .tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();

    // Sheet did NOT appear Ã¢â‚¬â€ flow advanced straight to phone-entry copy.
    expect(find.text(_dpdpAcceptCta), findsNothing);
    expect(find.text(strings.contactPhonePromptBhaiyaNeedsIt), findsOneWidget);

    // No NEW consent doc was written (still 1 from the seed).
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, hasLength(1));
  });

  test('ConsentRepo.recordConsent writes notice hash + version + locale',
      () async {
    final repo = ConsentRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(_shopId),
    );
    await repo.recordConsent(
      shopId: _shopId,
      uid: _customerUid,
      version: kDpdpConsentNoticeVersion,
      noticeText: kDpdpConsentNoticeText,
    );
    final logs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(logs.docs, hasLength(1));
    final data = logs.docs.first.data();
    expect(data['version'], kDpdpConsentNoticeVersion);
    expect(data['locale'], 'hi');
    expect((data['noticeHash'] as String).length, 64);
  });

  test('ConsentRepo.hasConsented returns false until first record', () async {
    final repo = ConsentRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(_shopId),
    );
    expect(await repo.hasConsented(_shopId, _customerUid), isFalse);
    await repo.recordConsent(
      shopId: _shopId,
      uid: _customerUid,
      version: kDpdpConsentNoticeVersion,
      noticeText: kDpdpConsentNoticeText,
    );
    expect(await repo.hasConsented(_shopId, _customerUid), isTrue);
  });
}

// -----------------------------------------------------------------------------
// Test doubles
// -----------------------------------------------------------------------------

/// Stand-in DraftController that returns a fixed non-empty draft so the
/// commit screen renders the order summary + commit button without needing
/// a Firestore round-trip.
class _StubDraftController extends AsyncNotifier<DraftState>
    implements DraftController {
  @override
  Future<DraftState> build() async {
    final project = Project(
      projectId: _projectId,
      shopId: _shopId,
      customerId: _customerUid,
      customerUid: _customerUid,
      state: ProjectState.draft,
      lineItems: const [
        LineItem(
          lineItemId: 'li-1',
          skuId: 'sku-1',
          skuName: 'अलमारी',
          quantity: 1,
          unitPriceInr: 18000,
        ),
      ],
      createdAt: DateTime(2026, 5, 1),
    );
    return DraftState(project: project, lineItems: project.lineItems);
  }

  @override
  Future<bool> addSku(InventorySku sku, {String? displayName}) async => false;
  @override
  Future<void> removeLineItem(String lineItemId) async {}
  @override
  Future<void> updateQuantity(String lineItemId, int newQuantity) async {}
  @override
  Future<void> undoRemoveLineItem(LineItem item) async {}
  @override
  Future<void> cancelDraft() async {}
}

/// Minimal AuthProvider stub for the consent gate. Only `currentUser` and
/// `authStateChanges` are exercised by the screen under test; the phone
/// methods record the fact they were called so the decline-path test can
/// assert non-invocation.
class _StubAuthProvider implements AuthProvider {
  _StubAuthProvider(AppUser? user) : _user = user;

  AppUser? _user;
  bool requestedPhoneVerification = false;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signInAnonymous() async {
    _user ??= const AppUser(
      uid: _customerUid,
      tier: AuthTier.anonymous,
      isAnonymous: true,
      isPhoneVerified: false,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<PhoneVerificationResult> requestPhoneVerification(
    String phoneE164,
  ) async {
    requestedPhoneVerification = true;
    return const PhoneVerificationResult(
      verificationId: 'fake-verification',
      codeExpiry: Duration(seconds: 60),
    );
  }

  @override
  Future<AppUser> confirmPhoneVerification(
    String verificationId,
    String code,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<AppUser> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
      Future.value(<String, dynamic>{});
}
