import 'package:flutter/material.dart';
import 'package:lib_core/lib_core.dart';

/// Standard Shopkeeper app bar using live shop theme tokens.
class ShopkeeperAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a Shopkeeper app bar with standardized contrast and typography.
  const ShopkeeperAppBar({
    super.key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  /// Visible title text.
  final String title;

  /// Optional trailing app bar actions.
  final List<Widget>? actions;

  /// Whether the leading back/menu affordance should be inserted.
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final titleStyle = theme.h2Deva.copyWith(
      fontSize: YugmaTypeScale.h3,
      color: theme.shopTextOnPrimary,
    );

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: theme.shopPrimary,
      foregroundColor: theme.shopTextOnPrimary,
      iconTheme: IconThemeData(color: theme.shopTextOnPrimary),
      actionsIconTheme: IconThemeData(color: theme.shopTextOnPrimary),
      titleTextStyle: titleStyle,
      title: Text(title, style: titleStyle),
      actions: actions,
    );
  }
}
