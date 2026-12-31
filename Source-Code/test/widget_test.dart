import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wordiva_app/app.dart';

void main() {
  testWidgets('Wordiva splash transitions to the welcome screen', (
    tester,
  ) async {
    await tester.pumpWidget(const WordivaApp());
    expect(find.text('Wordiva'), findsOneWidget);
    expect(find.text('A little space for your next big idea.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Wordiva'), findsOneWidget);
    expect(find.text('Thoughtful by design'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
