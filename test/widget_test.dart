import 'package:flutter_test/flutter_test.dart';

import 'package:quote_of_day_app/main.dart';

void main() {
  testWidgets('App shows loading then title', (WidgetTester tester) async {
    await tester.pumpWidget(const QuoteOfDayApp());

    expect(find.text('Quote of the Day'), findsOneWidget);
    expect(find.text('Daily Inspiration'), findsOneWidget);
    expect(find.text('Fetching inspiration...'), findsOneWidget);
  });
}
