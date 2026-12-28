import 'package:material_ui/material_ui.dart';

class FrightFlightClonePlatform extends StatelessWidget {
  const FrightFlightClonePlatform({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fright Flight Clone')),
      body: const Center(
        child: Text('The standalone comparison is available in the web build.'),
      ),
    );
  }
}
