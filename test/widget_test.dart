
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:know_your_rights/main.dart';
import 'package:know_your_rights/screens/onboarding_screen1.dart';

void main() {
  testWidgets(
    'Know Your Rights app launches successfully',
    (WidgetTester tester) async {

      // Launch the application.
      await tester.pumpWidget(const MyApp());

      // Verify that the MaterialApp is displayed.
      expect(find.byType(MaterialApp), findsOneWidget);

      // Verify that the application starts
      // with the onboarding screen.
      expect(find.byType(OnboardingScreen1), findsOneWidget);

      // Verify the application title.
      final app = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(app.title, 'Know Your Rights');
    },
  );
}
