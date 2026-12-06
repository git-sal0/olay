import 'package:flutter_test/flutter_test.dart';

import 'package:olay/main.dart';

void main() {
  testWidgets('EventApp builds and shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const EventApp());

    expect(find.text('Login Page'), findsOneWidget);
  });
}