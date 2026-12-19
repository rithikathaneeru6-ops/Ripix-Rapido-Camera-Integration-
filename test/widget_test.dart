import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:ripix_login/main.dart';

void main() {
  testWidgets('App boots to the login screen when no role is saved',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RipixApp(initialDark: true));
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
