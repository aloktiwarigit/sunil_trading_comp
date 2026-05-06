import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';
import 'package:shopkeeper_app/routes/router.dart';

void main() {
  group('operatorRoleCanAccessRoute', () {
    test('allows every operator onto shared operational routes', () {
      for (final role in OperatorRole.values) {
        expect(operatorRoleCanAccessRoute(role, '/home'), isTrue);
        expect(operatorRoleCanAccessRoute(role, '/dashboard'), isTrue);
        expect(operatorRoleCanAccessRoute(role, '/orders'), isTrue);
        expect(
          operatorRoleCanAccessRoute(role, '/orders/project-1/chat'),
          isTrue,
        );
        expect(operatorRoleCanAccessRoute(role, '/presence'), isTrue);
      }
    });

    test('enforces inventory and curation for bhaiya and beta only', () {
      for (final path in <String>[
        '/inventory',
        '/inventory/create',
        '/inventory/sku-1',
        '/golden-hour/sku-1',
        '/curation',
      ]) {
        expect(operatorRoleCanAccessRoute(OperatorRole.bhaiya, path), isTrue);
        expect(operatorRoleCanAccessRoute(OperatorRole.beta, path), isTrue);
        expect(operatorRoleCanAccessRoute(OperatorRole.munshi, path), isFalse);
      }
    });

    test('enforces udhaar for bhaiya and munshi only', () {
      for (final path in <String>['/udhaar', '/udhaar/ledger-1']) {
        expect(operatorRoleCanAccessRoute(OperatorRole.bhaiya, path), isTrue);
        expect(operatorRoleCanAccessRoute(OperatorRole.munshi, path), isTrue);
        expect(operatorRoleCanAccessRoute(OperatorRole.beta, path), isFalse);
      }
    });

    test('enforces settings, greeting, and deactivation for bhaiya only', () {
      for (final path in <String>['/settings', '/greeting', '/deactivate']) {
        expect(operatorRoleCanAccessRoute(OperatorRole.bhaiya, path), isTrue);
        expect(operatorRoleCanAccessRoute(OperatorRole.beta, path), isFalse);
        expect(operatorRoleCanAccessRoute(OperatorRole.munshi, path), isFalse);
      }
    });
  });
}
