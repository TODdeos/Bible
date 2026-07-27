import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bibble/presentation/app.dart';

void main() {
  testWidgets('Bibble app loads', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BibbleApp(),
      ),
    );

    expect(find.text('Bibble'), findsOneWidget);
    expect(find.byType(BibbleApp), findsOneWidget);
  });
}
