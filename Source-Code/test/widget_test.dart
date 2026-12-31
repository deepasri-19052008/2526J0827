import 'package:flutter_test/flutter_test.dart';

import 'package:wordiva_app/app.dart';

void main() {
  testWidgets('Wordiva app shell renders its welcome screen', (tester) async {
    await tester.pumpWidget(const WordivaApp());
    expect(find.text('Wordiva'), findsOneWidget);
    expect(find.text('Welcome to Wordiva'), findsOneWidget);
    expect(find.text('Thoughtful by design'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
