import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/app.dart';

void main() {
  testWidgets('renderiza navegacao principal', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RachaMatchApp()));

    expect(find.text('RachaMatch'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
  });
}
