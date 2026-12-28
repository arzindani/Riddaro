import 'package:material_ui/material_ui.dart';

import 'fright_flight_clone_stub.dart'
    if (dart.library.html) 'fright_flight_clone_web.dart';

class FrightFlightClonePage extends StatelessWidget {
  const FrightFlightClonePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FrightFlightClonePlatform();
  }
}
