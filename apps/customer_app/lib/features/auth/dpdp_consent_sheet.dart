// =============================================================================
// DPDP consent bottom sheet (Phase A5).
//
// Hindi consent copy mirrors docs/legal/dpdp-consent-notice-v0.1.md lines
// 38-59 verbatim. Implementation follows the spec at lines 63-74:
//   - Bottom sheet (NOT full-screen modal)
//   - Mukta 13sp body, color #666666
//   - Max 60% of screen height (scrollable)
//   - Primary CTA "OTP Confirm करें" → returns true (consent granted)
//   - Secondary CTA "सिर्फ़ देखें" → returns false (browse-only)
//
// Override of spec line 71 ("tap outside = NOT consenting"): the A5 brief
// requires isDismissible: false so users must make an explicit choice
// (DPDP §6 evidentiary integrity — "withdrawal of consent" must be a
// deliberate act, not an accidental dismiss).
//
// The notice text is exported as `kDpdpConsentNoticeText` so ConsentRepo
// can hash it (sha256) into noticeHash for the persisted record.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:url_launcher/url_launcher.dart';

/// Current notice version. Bump alongside any change to the visible text;
/// the version is stored in the consent record so we can re-prompt users
/// when the notice materially changes.
const String kDpdpConsentNoticeVersion = 'v0.1';

/// Privacy policy URL displayed in the sheet footer. Hosted on the
/// marketing site (Part B of the A5 plan creates the page).
const String kPrivacyPolicyUrl =
    'https://sunil-trading-company.yugmalabs.ai/privacy';

/// Hindi consent notice — matches docs/legal/dpdp-consent-notice-v0.1.md
/// lines 40-56 verbatim. Hashed into the consent record so a future audit
/// can prove which version of the notice the user actually saw.
const String kDpdpConsentNoticeText = '''
आगे बढ़ने से पहले, यह जानना ज़रूरी है:

जब आप कोई सामान ख़रीदने का फ़ैसला करते हैं, तो Yugma Dukaan आपका फ़ोन नंबर इसलिए माँगता है:
1. आपकी पहचान verify करने के लिए — एक SMS OTP भेजकर। यह सिर्फ़ यह पक्का करने के लिए है कि आप एक असली इंसान हैं।
2. दुकानदार से संपर्क के लिए — ताकि वो आपसे delivery की बात कर सकें।

हम क्या नहीं करते:
- आपका नंबर किसी विज्ञापन या marketing के लिए इस्तेमाल नहीं होता।
- आपका नंबर किसी और कंपनी को नहीं दिया जाता — सिर्फ़ आपके दुकानदार को।
- आपकी UPI/payment जानकारी हम store नहीं करते।

आपके अधिकार:
- आप कभी भी अपना data delete करवा सकते हैं — data-privacy@yugmalabs.ai पर email करें।
- आप कभी भी app छोड़कर consent वापस ले सकते हैं।
- आप पूछ सकते हैं कि हमारे पास आपका कौन सा data है।

"OTP Confirm करें" दबाने से आप ऊपर लिखी बातों से सहमत होते हैं।
''';

/// Show the DPDP consent bottom sheet and await the user's choice.
///
/// Returns:
///   - `true` if the user tapped the primary CTA (consent granted)
///   - `false` if the user tapped the secondary CTA (browse-only)
///
/// The sheet is non-dismissible — the future does not resolve until the
/// user picks one of the two CTAs.
Future<bool> showDpdpConsentSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(YugmaRadius.lg)),
    ),
    builder: (sheetContext) => const _DpdpConsentSheet(),
  );
  return result ?? false;
}

class _DpdpConsentSheet extends StatelessWidget {
  const _DpdpConsentSheet();

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final mediaHeight = MediaQuery.of(context).size.height;
    final maxHeight = mediaHeight * 0.6;

    // Spec lines 67-70: Mukta 13sp, color #666666.
    const bodyTextStyle = TextStyle(
      fontFamily: YugmaFonts.devaBody,
      package: 'lib_core',
      fontSize: 13.0,
      color: Color(0xFF666666),
      height: 1.55,
    );

    return PopScope(
      // Block Android system back-button dismissal — the user must explicitly
      // pick a CTA so we have evidentiary integrity on the consent record.
      canPop: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle (visual cue only — drag is disabled by enableDrag: false).
            Padding(
              padding: const EdgeInsets.only(top: YugmaSpacing.s2),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.shopDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Scrollable body.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  YugmaSpacing.s5,
                  YugmaSpacing.s4,
                  YugmaSpacing.s5,
                  YugmaSpacing.s3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kDpdpConsentNoticeText.trim(),
                      style: bodyTextStyle,
                    ),
                    const SizedBox(height: YugmaSpacing.s3),
                    // Privacy policy footer link.
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse(kPrivacyPolicyUrl);
                        // Use launchUrl directly — canLaunchUrl returns false
                        // for HTTPS on Android 11+ without an ACTION_VIEW query.
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: YugmaSpacing.s2,
                        ),
                        child: Text(
                          'Privacy Policy (पूरी)',
                          style: bodyTextStyle.copyWith(
                            color: theme.shopPrimary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // CTA bar — pinned to the bottom so it never scrolls off.
            Container(
              decoration: BoxDecoration(
                color: theme.shopSurface,
                border: Border(
                  top: BorderSide(color: theme.shopDivider, width: 1),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                YugmaSpacing.s4,
                YugmaSpacing.s3,
                YugmaSpacing.s4,
                YugmaSpacing.s4,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: theme.tapTargetMin,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.shopPrimary,
                          foregroundColor: theme.shopTextOnPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(YugmaRadius.md),
                          ),
                          textStyle: TextStyle(
                            fontFamily: theme.fontFamilyDevanagariBody,
                            package: 'lib_core',
                            fontSize: theme.isElderTier ? 18.0 : 15.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('OTP Confirm करें'),
                      ),
                    ),
                    const SizedBox(height: YugmaSpacing.s2),
                    SizedBox(
                      height: theme.tapTargetMin,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.shopTextSecondary,
                          textStyle: TextStyle(
                            fontFamily: theme.fontFamilyDevanagariBody,
                            package: 'lib_core',
                            fontSize: theme.isElderTier ? 16.0 : 14.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('सिर्फ़ देखें'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
