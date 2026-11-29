import 'package:flutter_test/flutter_test.dart';
import 'package:legal_nepal_frontend/main.dart';

void main() {
  testWidgets('LegalNepal app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const LegalNepalApp());
    await tester.pump();
    expect(find.byType(LegalNepalApp), findsOneWidget);
  });
}
