import 'package:flutter_test/flutter_test.dart';
import 'package:network_manager/main.dart';

void main() {
  testWidgets('NetworkManager renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NetworkManagerApp());
    expect(find.text('مدير الشبكة'), findsOneWidget);
    expect(find.text('فحص الشبكة'), findsOneWidget);
  });
}
