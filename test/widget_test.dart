import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/main.dart';

void main() {
  testWidgets('the app starts and shows the puzzle number', (tester) async {
    await tester.pumpWidget(const PixelHunchApp());
    expect(find.textContaining('Pixel Hunch #'), findsOneWidget);
  });
}
