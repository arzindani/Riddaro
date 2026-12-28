import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

const _viewType = 'riddaro-fright-flight-clone';
bool _registered = false;

class FrightFlightClonePlatform extends StatelessWidget {
  const FrightFlightClonePlatform({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_registered) {
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (viewId) {
        final iframe = web.HTMLIFrameElement()
          ..src = Uri.base.resolve('fright-flight/index.html').toString()
          ..allowFullscreen = true;
        iframe.style
          ..border = '0'
          ..width = '100%'
          ..height = '100%';
        return iframe;
      });
      _registered = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Fright Flight Clone')),
      body: const SizedBox.expand(child: HtmlElementView(viewType: _viewType)),
    );
  }
}
