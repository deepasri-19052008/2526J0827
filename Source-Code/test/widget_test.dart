import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wordiva_app/app.dart';
import 'package:wordiva_app/screens/login_screen.dart';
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
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Wordiva'), findsOneWidget);
    expect(find.text('Thoughtful by design'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('login validates inputs and toggles password visibility', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('email-field')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'short',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);

    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });
}
