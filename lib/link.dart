import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Talks to Mega Hub + on your PC (same Wi-Fi). Port 47890.
const int kPort = 47890;

class Pc {
  final String host;
  final String name;
  Pc(this.host, this.name);
}

class Saved {
  final String host, token, name;
  Saved(this.host, this.token, this.name);
}

class Link {
  /// What the last search looked at (shown to help when nothing is found).
  static String lastInfo = '';

  static bool _isPrivate(List<String> p) =>
      p[0] == '10' || (p[0] == '192' && p[1] == '168') || (p[0] == '172' && int.tryParse(p[1]) != null && int.parse(p[1]) >= 16 && int.parse(p[1]) <= 31);

  /// Looks through your home Wi-Fi for a PC running Mega Hub +. Mobile data is ignored.
  static Future<List<Pc>> find() async {
    final found = <Pc>[];
    final bases = <String>{};
    final seen = <String>[];
    for (final ni in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      final n = ni.name.toLowerCase();
      final mobile = n.startsWith('rmnet') || n.startsWith('ccmni') || n.startsWith('pdp') || n.startsWith('tun') || n.startsWith('dummy') || n.startsWith('v4-') || n.startsWith('clat');
      for (final a in ni.addresses) {
        final p = a.address.split('.');
        if (a.isLoopback || p.length != 4 || mobile) continue;
        seen.add('${ni.name} ${a.address}');
        if (_isPrivate(p)) bases.add('${p[0]}.${p[1]}.${p[2]}');
      }
    }
    lastInfo = bases.isEmpty ? 'The phone is not on a home Wi-Fi network (mobile data does not count).' : 'Looked at ${bases.map((b) => '$b.x').join(', ')}';
    Future<void> probe(String ip) async {
      try {
        final r = await http.get(Uri.parse('http://$ip:$kPort/hello')).timeout(const Duration(milliseconds: 1200));
        final j = jsonDecode(r.body);
        if (j['app'] == 'MegaHubPlus' && !found.any((f) => f.host == ip)) found.add(Pc(ip, '${j['pc']}'));
      } catch (_) {}
    }
    for (final base in bases) {
      for (var start = 1; start < 255; start += 64) {
        await Future.wait([for (var i = start; i < start + 64 && i < 255; i++) probe('$base.$i')]);
        if (found.isNotEmpty) break;
      }
    }
    return found;
  }

  /// Pairs with the 6-digit code shown on the PC in Settings. Returns null when it worked, otherwise a short problem text.
  static Future<String?> pair(String host, String code) async {
    try {
      final r = await http
          .post(Uri.parse('http://$host:$kPort/pair'), body: jsonEncode({'code': code, 'device': 'Mega Mobile'}))
          .timeout(const Duration(seconds: 6));
      final j = jsonDecode(r.body);
      if (r.statusCode == 200) {
        final sp = await SharedPreferences.getInstance();
        await sp.setString('host', host);
        await sp.setString('token', '${j['token']}');
        await sp.setString('pc', '${j['pc']}');
        return null;
      }
      return '${j['error'] ?? 'Could not pair'}';
    } catch (_) {
      return 'Could not reach the PC. Is Mega Hub + open on the same Wi-Fi?';
    }
  }

  static Future<Saved?> saved() async {
    final sp = await SharedPreferences.getInstance();
    final h = sp.getString('host'), t = sp.getString('token');
    if (h == null || t == null) return null;
    return Saved(h, t, sp.getString('pc') ?? 'PC');
  }

  static Future<bool> online(Saved s) async {
    try {
      await http.get(Uri.parse('http://${s.host}:$kPort/hello')).timeout(const Duration(seconds: 2));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> forget() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove('host');
    await sp.remove('token');
    await sp.remove('pc');
  }

  /// Asks the PC something that needs the paired token (screens and so on). Returns the PC's answer, or null if it could not be reached.
  static Future<Map<String, dynamic>?> call(String path, {Map<String, dynamic>? body}) async {
    final s = await saved();
    if (s == null) return null;
    try {
      final uri = Uri.parse('http://${s.host}:$kPort$path');
      final h = {'X-Token': s.token};
      final r = body == null
          ? await http.get(uri, headers: h).timeout(const Duration(seconds: 4))
          : await http.post(uri, headers: h, body: jsonEncode(body)).timeout(const Duration(seconds: 6));
      final j = jsonDecode(r.body);
      if (j is Map<String, dynamic>) { j['_status'] = r.statusCode; return j; }
      return null;
    } catch (_) {
      return null;
    }
  }
}
