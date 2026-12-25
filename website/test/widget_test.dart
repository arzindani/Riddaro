import 'package:riddaro_website/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Riddaro website renders its brand story', (tester) async {
    await tester.pumpWidget(const RiddaroWebsite());
    expect(find.text('Small games.\nBright ideas.'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
  });
}
