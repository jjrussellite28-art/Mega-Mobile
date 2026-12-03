import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'theme.dart';

// Update Mega Mobile from inside the app (Android): gets the newest file from our GitHub release and opens Android's install screen.
const String updateTag = 'Beta';   // the test build changes this to its own release
const String _repo = 'jjrussellite28-art/Mega-Mobile';

class UpdateCard extends StatefulWidget {
  const UpdateCard({super.key});
  @override
  State<UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<UpdateCard> {
  static const _ch = MethodChannel('mega/stream');
  bool busy = false;
  String msg = '';

  Future<void> _update() async {
    setState(() { busy = true; msg = 'Looking for the newest version…'; });
    try {
      final r = await http.get(Uri.parse('https://api.github.com/repos/$_repo/releases/tags/$updateTag'), headers: {'User-Agent': 'MegaMobile'}).timeout(const Duration(seconds: 20));
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      final assets = (j['assets'] as List).cast<Map<String, dynamic>>();
      final a = assets.firstWhere((x) => (x['name'] as String).endsWith('.apk'));
      setState(() => msg = 'Downloading ${((a['size'] as int) / 1048576).round()} MB… then Android asks you to install.');
      await _ch.invokeMethod('install', {'url': a['browser_download_url']});
      setState(() => msg = 'Press Install on the Android screen. If it says "not allowed", allow installs from Mega Mobile, then press Update again.');
    } on MissingPluginException {
      setState(() => msg = 'Updating from inside the app is Android only.');
    } catch (e) {
      setState(() => msg = 'Could not update: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Update Mega Mobile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Gets the newest version. Nothing else to download.', style: TextStyle(color: Color(0xCCFFFFFF))),
        const SizedBox(height: 12),
        Glow(label: busy ? 'Working…' : 'Update now', onTap: _update, busy: busy),
        if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(msg, style: const TextStyle(color: Color(0xFFFFC27A)))),
      ]),
    );
  }
}
