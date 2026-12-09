import 'package:flutter_test/flutter_test.dart';
import 'package:skyverse/main.dart';

void main() {
  testWidgets('app boots into the splash screen', (tester) async {
    await tester.pumpWidget(const SkyVerseApp());
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('SkyVerse'), findsOneWidget);
  });
}
