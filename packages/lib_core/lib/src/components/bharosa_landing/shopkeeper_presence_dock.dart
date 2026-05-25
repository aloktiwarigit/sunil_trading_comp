// Shopkeeper Presence Dock - persistent customer bottom navigation.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../locale/strings_base.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';
import 'shopkeeper_face_frame.dart';

/// Bottom dock with showroom identity, presence status, and primary navigation.
class ShopkeeperPresenceDock extends StatelessWidget {
  /// Called when the "My List" navigation target is tapped.
  final VoidCallback? onMyListTap;

  /// Called when the "Orders" navigation target is tapped.
  final VoidCallback? onOrdersTap;

  /// Called when the "Account" navigation target is tapped.
  final VoidCallback? onUdhaarTap;

  /// Current selected target. Supported values: list, orders, account.
  final String? activeDestination;

  /// Locale strings for status labels.
  final AppStrings strings;

  /// Current shopkeeper presence status. Values mirror the shopkeeper app:
  /// available, away, busyWithCustomer, atEvent.
  final String presenceStatus;

  const ShopkeeperPresenceDock({
    super.key,
    required this.strings,
    this.presenceStatus = 'available',
    this.onMyListTap,
    this.onOrdersTap,
    this.onUdhaarTap,
    this.activeDestination,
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
    final navButtons = <Widget>[
      if (onMyListTap != null)
        _DockNavButton(
          icon: Icons.list_alt_rounded,
          label: isEnglish ? 'List' : 'सूची',
          onTap: onMyListTap!,
          active: activeDestination == 'list',
          theme: theme,
          fontFamily: bodyFont,
        ),
      if (onOrdersTap != null)
        _DockNavButton(
          icon: Icons.receipt_long_rounded,
          label: isEnglish ? 'Orders' : 'ऑर्डर',
          onTap: onOrdersTap!,
          active: activeDestination == 'orders',
          theme: theme,
          fontFamily: bodyFont,
        ),
      if (onUdhaarTap != null)
        _DockNavButton(
          icon: Icons.account_balance_wallet_outlined,
          label: isEnglish ? 'Account' : 'खाता',
          onTap: onUdhaarTap!,
          active: activeDestination == 'account',
          theme: theme,
          fontFamily: bodyFont,
        ),
    ];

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
          Stack(
            children: [
              const ShopkeeperFaceFrame(size: 36),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brandName,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: theme.isElderTier ? 16 : 14,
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
          if (navButtons.isNotEmpty) ...[
            const SizedBox(width: YugmaSpacing.s1),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: navButtons,
            ),
          ],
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

/// Compact icon and text button for dock navigation targets.
class _DockNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final YugmaThemeExtension theme;
  final String fontFamily;

  const _DockNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.active,
    required this.theme,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    final width = theme.isElderTier ? 58.0 : 52.0;
    final height = theme.isElderTier ? 48.0 : 44.0;
    final foreground = active ? theme.shopPrimary : theme.shopTextSecondary;
    final background = active
        ? theme.shopPrimary.withValues(alpha: 0.12)
        : theme.shopPrimary.withValues(alpha: 0.06);
    void handleTap() {
      HapticFeedback.lightImpact();
      onTap();
    }

    return Padding(
      padding: const EdgeInsets.only(left: YugmaSpacing.s1),
      child: Semantics(
        button: true,
        label: label,
        selected: active,
        onTap: handleTap,
        child: ExcludeSemantics(
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: handleTap,
              child: SizedBox(
                width: width,
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: foreground,
                      size: theme.isElderTier ? 20 : 18,
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          color: foreground,
                          fontSize: theme.isElderTier ? 10 : 9,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w700,
                          height: YugmaLineHeights.tight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
