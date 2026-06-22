import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('device E2E placeholder — enable after API keys configured', (tester) async {
    expect(true, isTrue);
  }, skip: true);
}
