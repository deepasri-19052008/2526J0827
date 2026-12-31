import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wordiva_app/app.dart';
import 'package:wordiva_app/screens/onboarding_screen.dart';

void main() {
  testWidgets('Wordiva splash transitions to onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const WordivaApp());
    expect(find.text('Wordiva'), findsOneWidget);
    expect(find.text('A little space for your next big idea.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('See your rainwater potential'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('onboarding navigates through features and opens Wordiva', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen()),
    );
    expect(find.text('See your rainwater potential'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Plan the right storage'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Learn and keep track'), findsOneWidget);
    expect(find.text('Explore Wordiva'), findsOneWidget);

    await tester.tap(find.text('Explore Wordiva'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Wordiva'), findsOneWidget);
    expect(find.text('Thoughtful by design'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
