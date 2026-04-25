import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quillio/app.dart';

void main() {
  testWidgets('Quillio app loads home', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuillioApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Quillio'), findsOneWidget);
  });
}
