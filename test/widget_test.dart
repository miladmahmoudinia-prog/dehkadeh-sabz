import 'package:flutter_test/flutter_test.dart';
import 'package:mashrajab_kababi/main.dart';

void main() {
  testWidgets('MashRajabApp renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MashRajabApp());
    await tester.pump();
    expect(find.text('مَش‌رجبِ رشتی'), findsOneWidget);
  });
}
