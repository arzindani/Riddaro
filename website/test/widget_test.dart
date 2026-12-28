import 'package:riddaro_website/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Riddaro website renders its brand story', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RiddaroWebsite());
    await tester.pumpAndSettle();
    expect(find.text('Small games.\nBright ideas.'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(
      find.text(
        'This website uses essential local storage only. Optional analytics and advertising cookies are not enabled.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This website uses essential local storage only. Optional analytics and advertising cookies are not enabled.',
      ),
      findsNothing,
    );
  });
}
