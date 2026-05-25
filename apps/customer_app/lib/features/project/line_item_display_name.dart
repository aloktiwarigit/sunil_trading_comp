import 'package:customer_app/features/browse/shortlist_providers.dart';
import 'package:lib_core/lib_core.dart';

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
