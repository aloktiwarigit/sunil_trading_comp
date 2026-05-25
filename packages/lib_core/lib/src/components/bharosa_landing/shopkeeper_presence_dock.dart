// Shopkeeper Presence Dock — replaces bottom-tab navigation.
//
// Bottom customer dock with shop/team presence and quick navigation.
//
// Maps to PRD B1.2 AC #5. Persists on EVERY customer-facing screen.
// Contains: face frame (44dp), name, presence status, voice-note play.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../locale/strings_base.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';
import 'shopkeeper_face_frame.dart';

/// Top-anchored presence dock with showroom avatar, brand, status,
/// and quick voice-note play button.
class ShopkeeperPresenceDock extends StatelessWidget {
  /// Called when the voice note quick-play button is tapped.
  final VoidCallback onVoiceNote;

  /// Called when the "My List" (draft) navigation target is tapped.
  final VoidCallback? onMyListTap;

  /// Called when the "My Orders" navigation target is tapped.
  final VoidCallback? onOrdersTap;

  /// Called when the "Udhaar" navigation target is tapped.
  final VoidCallback? onUdhaarTap;

  /// Locale strings for status labels.
  final AppStrings strings;

  /// Current shopkeeper presence status. Values mirror the shopkeeper app:
  /// available, away, busyWithCustomer, atEvent.
  final String presenceStatus;

  const ShopkeeperPresenceDock({
    super.key,
    required this.onVoiceNote,
    required this.strings,
    this.presenceStatus = 'available',
    this.onMyListTap,
    this.onOrdersTap,
    this.onUdhaarTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final statusColor = _statusColor(theme);
    final isEnglish = strings.localeCode == 'en';
    final brandName = isEnglish ? theme.brandNameEnglish : theme.brandName;
    final displayFont = isEnglish
        ? theme.fontFamilyEnglishDisplay
        : theme.fontFamilyDevanagariDisplay;
    final bodyFont = isEnglish
        ? theme.fontFamilyEnglishBody
        : theme.fontFamilyDevanagariBody;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YugmaSpacing.s4,
        vertical: YugmaSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: theme.shopSurface,
        border: Border(
          top: BorderSide(color: theme.shopDivider, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shopAccent.withValues(alpha: 0.15),
            blurRadius: 0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Mini showroom frame with status dot
          Stack(
            children: [
              const ShopkeeperFaceFrame(size: 38),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.shopSurface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: YugmaSpacing.s2),
          // Brand + showroom status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brandName,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: theme.isElderTier ? 17 : 15,
                    color: theme.shopPrimary,
                    height: YugmaLineHeights.tight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _statusLabel,
                  style: TextStyle(
                    fontFamily: bodyFont,
                    fontSize: theme.isElderTier ? 12 : 11,
                    color: theme.shopTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Navigation targets — "My List" and "My Orders"
          if (onMyListTap != null)
            _DockNavButton(
              icon: Icons.list_alt_rounded,
              onTap: onMyListTap!,
              theme: theme,
            ),
          if (onOrdersTap != null)
            _DockNavButton(
              icon: Icons.receipt_long_rounded,
              onTap: onOrdersTap!,
              theme: theme,
            ),
          if (onUdhaarTap != null)
            _DockNavButton(
              icon: Icons.account_balance_wallet_outlined,
              onTap: onUdhaarTap!,
              theme: theme,
            ),
          if (onMyListTap != null || onOrdersTap != null || onUdhaarTap != null)
            const SizedBox(width: YugmaSpacing.s2),
          // Voice note quick-play button
          Material(
            color: theme.shopAccent,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.lightImpact();
                onVoiceNote();
              },
              child: SizedBox(
                width: theme.tapTargetMin * 0.83,
                height: theme.tapTargetMin * 0.83,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: theme.shopPrimaryDeep,
                  size: theme.isElderTier ? 22 : 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _statusLabel => switch (presenceStatus) {
        'away' => strings.presenceAway,
        'busyWithCustomer' => strings.presenceBusyWithCustomer,
        'atEvent' => strings.presenceAtEvent,
        _ => strings.presenceStatusAvailable,
      };

  Color _statusColor(YugmaThemeExtension theme) => switch (presenceStatus) {
        'away' || 'atEvent' => theme.shopAccent,
        'busyWithCustomer' => YugmaColors.info,
        _ => YugmaColors.success,
      };
}

/// Compact icon button for dock navigation targets.
class _DockNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final YugmaThemeExtension theme;

  const _DockNavButton({
    required this.icon,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final size = theme.tapTargetMin * 0.83;
    return Padding(
      padding: const EdgeInsets.only(right: YugmaSpacing.s1),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: theme.shopTextSecondary,
            size: theme.isElderTier ? 22 : 18,
          ),
        ),
      ),
    );
  }
}
