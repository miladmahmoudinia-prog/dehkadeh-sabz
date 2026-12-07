import 'package:flutter_test/flutter_test.dart';
import 'package:dehkadeh_sabz/main.dart';

void main() {
  testWidgets('DehkadehSabzApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const DehkadehSabzApp());
    await tester.pump();
    expect(find.byType(DehkadehSabzApp), findsOneWidget);
  });
}
