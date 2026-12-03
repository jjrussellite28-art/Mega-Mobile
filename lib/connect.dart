import 'package:flutter/material.dart';

import 'link.dart';
import 'theme.dart';
import 'update.dart';

// The Connect page: find your PC on the home Wi-Fi, type the 6-digit code shown on the PC, done.
class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});
  @override
  State<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectPage> {
  Saved? saved;
  bool online = false;
  bool searching = false, pairing = false, searched = false, typeIt = false;
  List<Pc> pcs = [];
  Pc? chosen;
  String? problem;
  final code = TextEditingController();
  final manual = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Link.saved();
    var on = false;
    if (s != null) on = await Link.online(s);
    if (mounted) setState(() { saved = s; online = on; });
  }

  Future<void> _search() async {
    setState(() { searching = true; problem = null; });
    final r = await Link.find();
    if (!mounted) return;
    setState(() { pcs = r; searching = false; searched = true; chosen = r.isNotEmpty ? r.first : null; });
  }

  Future<void> _pair() async {
    final host = chosen?.host ?? manual.text.trim();
    if (host.isEmpty || code.text.replaceAll(' ', '').length != 6) {
      setState(() => problem = 'Pick your PC and type the 6-digit code.');
      return;
    }
    setState(() { pairing = true; problem = null; });
    final err = await Link.pair(host, code.text.trim());
    if (!mounted) return;
    setState(() => pairing = false);
    if (err == null) { code.clear(); await _load(); } else { setState(() => problem = err); }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
      Row(children: [
        Container(
          width: 44, height: 44, alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Color(0xFF3F8CE0), Color(0xFF3FE0D0)])),
          child: const Text('M+', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF07202A))),
        ),
        const SizedBox(width: 12),
        const Text('Mega Mobile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      ]),
      const SizedBox(height: 20),
      if (saved != null) _connected() else _pairing(),
      const SizedBox(height: 16),
      const UpdateCard(),
    ]);
  }

  Widget _connected() {
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.circle, size: 12, color: online ? Neon.teal : const Color(0xFFE0A03F)),
          const SizedBox(width: 8),
          Text(online ? 'Connected' : 'PC not reachable', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Neon.teal)),
        ]),
        const SizedBox(height: 10),
        Text(saved!.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        Text(saved!.host, style: const TextStyle(color: Color(0x99FFFFFF))),
        const SizedBox(height: 18),
        if (!online) const Padding(padding: EdgeInsets.only(bottom: 14), child: Text('Open Mega Hub + on your PC and join the same Wi-Fi.', style: TextStyle(color: Color(0xCCFFFFFF)))),
        Row(children: [
          Expanded(child: Glow(label: 'Check again', onTap: _load)),
          const SizedBox(width: 12),
          TextButton(onPressed: () async { await Link.forget(); await _load(); }, child: const Text('Disconnect')),
        ]),
      ]),
    );
  }

  Widget _pairing() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('1  Find your PC', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Open Mega Hub + on your PC, then press Find. Both must be on the same Wi-Fi.', style: TextStyle(color: Color(0xCCFFFFFF))),
          const SizedBox(height: 14),
          Glow(label: searching ? 'Looking…' : (searched ? 'Look again' : 'Find my PC'), onTap: _search, busy: searching),
          if (searched && pcs.isEmpty) ...[
            const SizedBox(height: 12),
            Text('No PC found. ${Link.lastInfo}', style: const TextStyle(color: Color(0xFFFFC27A), fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Check that Mega Hub + is open on the PC and that Windows allowed it on private networks (press Allow if it asks).', style: TextStyle(color: Color(0xCCFFFFFF))),
          ],
          if (searched && pcs.isEmpty || typeIt) ...[
            const SizedBox(height: 10),
            const Text('Or type the PC address (Mega Hub + › Settings › Network & Power › Phone app):', style: TextStyle(color: Color(0xCCFFFFFF))),
            const SizedBox(height: 8),
            TextField(controller: manual, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '192.168.1.20')),
          ] else
            Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => setState(() => typeIt = true), child: const Text('Type the address instead'))),
          for (final p in pcs)
            RadioListTile<Pc>(
              value: p, groupValue: chosen, onChanged: (v) => setState(() => chosen = v),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(p.host),
              activeColor: Neon.teal, contentPadding: EdgeInsets.zero,
            ),
        ]),
      ),
      const SizedBox(height: 16),
      Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('2  Type the code', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('On the PC: Settings › Network & Power › Phone app. It shows 6 digits.', style: TextStyle(color: Color(0xCCFFFFFF))),
          const SizedBox(height: 12),
          TextField(
            controller: code, keyboardType: TextInputType.number, maxLength: 7,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 32, letterSpacing: 6, fontWeight: FontWeight.w800),
            decoration: const InputDecoration(border: OutlineInputBorder(), counterText: '', hintText: '000 000'),
          ),
          if (problem != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(problem!, style: const TextStyle(color: Color(0xFFFF8A80), fontWeight: FontWeight.w600))),
          const SizedBox(height: 14),
          Glow(label: 'Connect', onTap: _pair, busy: pairing),
        ]),
      ),
    ]);
  }
}
