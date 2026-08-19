import 'package:flutter_test/flutter_test.dart';
import 'package:student_portal/main.dart';

void main() {
  testWidgets('Student Portal app starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentPortalApp());

    expect(find.text('Student Portal'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}