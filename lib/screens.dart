import 'dart:async';

import 'package:flutter/material.dart';

import 'link.dart';
import 'theme.dart';

// Screens tab: see the screens your PC found, switch Couch mode / PC mode, flash a number on every screen,
// and pull Mega Hub + onto the screen you are looking at. All the real work happens on the PC.
class ScreensPage extends StatefulWidget {
  const ScreensPage({super.key});
  @override
  State<ScreensPage> createState() => _ScreensPageState();
}

class _ScreensPageState extends State<ScreensPage> {
  Map<String, dynamic>? info;
  bool paired = true, loading = true, busy = false;
  String note = '';
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _load();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    final s = await Link.saved();
    if (s == null) {
      if (mounted) setState(() { paired = false; loading = false; });
      return;
    }
    if (!quiet && mounted) setState(() => loading = true);
    final r = await Link.call('/screens');
    if (!mounted) return;
    setState(() {
      paired = true;
      loading = false;
      if (r != null && r['_status'] == 200) {
        info = r;
        note = '';
      } else if (r != null && r['_status'] == 401) {
        note = 'The PC does not know this phone any more. Pair again on the Connect tab.';
      } else {
        info = null;
        note = 'Cannot reach the PC. Is Mega Hub + open on the same Wi-Fi?';
      }
    });
  }

  Future<void> _do(String path, Map<String, dynamic> body, String ok) async {
    setState(() { busy = true; note = ''; });
    final r = await Link.call(path, body: body);
    if (!mounted) return;
    setState(() {
      busy = false;
      if (r == null) {
        note = 'Cannot reach the PC.';
      } else if (r['_status'] == 200) {
        note = ok;
      } else {
        note = '${r['error'] ?? 'The PC said no.'}';
      }
    });
    _load(quiet: true);
  }

  Future<void> _switch(String mode) async {
    final nice = mode == 'couch' ? 'Couch mode' : 'PC mode';
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Switch to $nice?'),
        content: const Text('The PC moves to that mode\'s saved screens. If something looks wrong the PC goes back by itself after 15 seconds.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Switch')),
        ],
      ),
    );
    if (yes == true) await _do('/screens/mode', {'mode': mode}, 'Switching to $nice…');
  }

  Future<void> _resetLock() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset the screen lock?'),
        content: const Text('This turns the lock off. Make a new one later on the PC (Settings > Screens > Screen lock).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
        ],
      ),
    );
    if (yes == true) await _do('/screens/resetlock', {}, 'The lock is off.');
  }

  Widget _modeCard(String mode, String title, String text, IconData icon) {
    final on = info != null && info!['mode'] == mode;
    return Expanded(
      child: GestureDetector(
        onTap: (busy || on || info == null) ? null : () => _switch(mode),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: on ? const Color(0x553F8CE0) : const Color(0x22FFFFFF),
            border: Border.all(color: on ? Neon.blue : const Color(0x33FFFFFF), width: on ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: on ? Neon.teal : Colors.white70, size: 30),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(text, style: const TextStyle(fontSize: 13, color: Color(0xCCFFFFFF))),
            const SizedBox(height: 8),
            Text(on ? 'IN USE' : 'Tap to switch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: on ? Neon.teal : Colors.white54)),
          ]),
        ),
      ),
    );
  }

  Widget _screenCard(Map<String, dynamic> s) {
    final role = '${s['role'] ?? ''}';
    final here = s['here'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0x22FFFFFF),
        border: Border.all(color: here ? Neon.teal : const Color(0x33FFFFFF), width: here ? 2 : 1),
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46, alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: const Color(0x553F8CE0)),
          child: Text('${s['n']}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${s['name']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${s['w']} x ${s['h']}${s['primary'] == true ? '  ·  main Windows screen' : ''}', style: const TextStyle(fontSize: 12, color: Color(0x99FFFFFF))),
            if (role.isNotEmpty) Text(role, style: const TextStyle(fontSize: 12, color: Neon.teal, fontWeight: FontWeight.w700)),
          ]),
        ),
        if (here)
          const Text('Mega Hub + is here', style: TextStyle(fontSize: 12, color: Neon.teal, fontWeight: FontWeight.w700))
        else
          TextButton(onPressed: busy ? null : () => _do('/screens/bring', {'n': s['n']}, 'Moved Mega Hub + to screen ${s['n']}.'), child: const Text('Bring here')),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = (info?['screens'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
      Row(children: [
        const Expanded(child: Text('Screens', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
        IconButton(onPressed: loading ? null : () => _load(), icon: const Icon(Icons.refresh_rounded)),
      ]),
      const SizedBox(height: 6),
      if (!paired)
        const Glass(child: Text('Connect to your PC first (Connect tab), then your screens show up here.', style: TextStyle(fontSize: 16)))
      else ...[
        if (loading && info == null) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
        if (info != null) ...[
          if (info!['locked'] == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                const Expanded(child: Text('Locked on the PC. Unlock it there, or reset it here.', style: TextStyle(color: Color(0xFFFFC27A), fontWeight: FontWeight.w700))),
                TextButton(onPressed: busy ? null : _resetLock, child: const Text('Reset the lock')),
              ]),
            ),
          if (info!['pending'] == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Glass(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Keep these screens?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('If you do nothing the PC goes back by itself in a few seconds.', style: TextStyle(color: Color(0xCCFFFFFF))),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Glow(label: 'Keep', onTap: () => _do('/screens/keep', {}, 'Kept.'))),
                    const SizedBox(width: 12),
                    TextButton(onPressed: () => _do('/screens/undo', {}, 'Went back.'), child: const Text('Go back')),
                  ]),
                ]),
              ),
            ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _modeCard('couch', 'Couch mode', 'Full screen, controller first.', Icons.weekend_rounded),
            const SizedBox(width: 12),
            _modeCard('pc', 'PC mode', 'Normal window.', Icons.desktop_windows_rounded),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text('${screens.length} screen${screens.length == 1 ? '' : 's'} found', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            TextButton(onPressed: busy ? null : () => _do('/screens/identify', {}, 'Numbers are showing on your screens.'), child: const Text('Identify')),
          ]),
          const SizedBox(height: 6),
          for (final s in screens) _screenCard(s),
        ],
        if (note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(note, style: const TextStyle(color: Color(0xFFFFC27A), fontWeight: FontWeight.w600))),
      ],
    ]);
  }
}
