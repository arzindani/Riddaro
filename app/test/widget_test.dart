import 'package:riddaro_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Riddaro home renders the catalog', (tester) async {
    await tester.pumpWidget(const RiddaroApp());
    expect(find.text('A little challenge\nevery day.'), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
    expect(find.text('Letterline'), findsOneWidget);
    expect(find.text('Switchback'), findsOneWidget);
  });
}
