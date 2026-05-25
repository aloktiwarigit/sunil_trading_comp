import 'package:customer_app/features/browse/shortlist_providers.dart';
import 'package:lib_core/lib_core.dart';

/// Returns the locale-appropriate demo SKU label for persisted line items.
///
/// Local demo drafts can outlive a locale switch, so their stored [LineItem]
/// `skuName` may be Hindi while the current screen is in English. For known
/// Aarav demo SKUs, resolve the display name from the SKU catalog instead of
/// trusting the persisted label.
String localizedLineItemName(
  LineItem item,
  AppStrings strings, {
  String? shopId,
}) {
  final skus = demoLandingSkusForShop(shopId ?? ShopIdProvider.flagshipShopId);
  for (final sku in skus) {
    if (sku.skuId == item.skuId) {
      return strings.localeCode == 'en' ? sku.name : sku.nameDevanagari;
    }
  }
  return item.skuName;
}
