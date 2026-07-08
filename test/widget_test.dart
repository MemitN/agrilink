// Basic smoke test: verifies the app builds and shows its landing content
// without throwing. Flutter's default template test referenced a generic
// `MyApp` class that doesn't exist in this project — this version points
// at the real entry point, `AgrilinkApp`, defined in lib/main.dart.

import 'package:flutter_test/flutter_test.dart';

import 'package:agrilink/main.dart';

void main() {
  testWidgets('App launches and shows the Agrilink wordmark', (WidgetTester tester) async {
    await tester.pumpWidget(const AgrilinkApp());

    // Let the first frame and any post-frame callbacks settle.
    await tester.pumpAndSettle();

    expect(find.text('Agrilink'), findsOneWidget);
  });
}
