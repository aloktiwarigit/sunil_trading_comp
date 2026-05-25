import 'package:customer_app/features/project/line_item_display_name.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

void main() {
  group('localizedLineItemName', () {
    test('uses current locale for known demo SKU names', () {
      const item = LineItem(
        lineItemId: 'line-1',
        skuId: 'demo-new-home-package',
        skuName: 'मॉडर्न न्यू होम पैकेज',
        quantity: 1,
        unitPriceInr: 168000,
      );

      expect(
        localizedLineItemName(item, const AppStringsEn()),
        'Modern New Home Package',
      );
      expect(
        localizedLineItemName(item, const AppStringsHi()),
        'मॉडर्न न्यू होम पैकेज',
      );
    });

    test('keeps stored label for unknown real SKU names', () {
      const item = LineItem(
        lineItemId: 'line-2',
        skuId: 'real-shop-sku',
        skuName: 'Custom Wardrobe',
        quantity: 1,
        unitPriceInr: 82000,
      );

      expect(
        localizedLineItemName(item, const AppStringsEn()),
        'Custom Wardrobe',
      );
    });
  });
}
