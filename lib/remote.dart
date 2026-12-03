import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

// Remote tab: plays your PC on this phone. The streaming engine is Moonlight's open-source code (GPL-3.0),
// built into this app, so nothing else needs installing. Your PC runs Sunshine (Mega Hub + > Settings > Phone > Remote play).
class RemotePage extends StatefulWidget {
  const RemotePage({super.key});
  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  static const _ch = MethodChannel('mega/stream');
  String msg = '';

  Future<void> _open() async {
    try {
      await _ch.invokeMethod('open');
    } on MissingPluginException {
      setState(() => msg = 'Streaming is not in this version of the app yet.');
    } catch (e) {
      setState(() => msg = 'Could not open streaming: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Glass(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cast_connected_rounded, size: 64, color: Neon.teal),
            const SizedBox(height: 14),
            const Text('Remote play', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Play your PC on this screen. On the PC: Mega Hub + > Settings > Phone > Remote play > install the streaming server. Then press Play on PC, pick your PC, and type the PIN it shows into the PC page.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Color(0xCCFFFFFF))),
            const SizedBox(height: 18),
            FilledButton.icon(onPressed: _open, icon: const Icon(Icons.play_arrow_rounded), label: const Text('Play on PC')),
            if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFF5C542)))),
            const SizedBox(height: 14),
            const Text('Streaming by Moonlight and Sunshine (GPL-3.0)', style: TextStyle(fontSize: 12, color: Color(0x99FFFFFF))),
          ]),
        ),
      ),
    );
  }
}
