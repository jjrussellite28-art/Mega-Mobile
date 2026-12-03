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
  /// Looks through your home network for a PC running Mega Hub +.
  static Future<List<Pc>> find() async {
    final found = <Pc>[];
    String? mine;
    for (final ni in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      for (final a in ni.addresses) {
        final p = a.address.split('.');
        if (a.isLoopback || p.length != 4) continue;
        if (p[0] == '10' || (p[0] == '192' && p[1] == '168') || (p[0] == '172')) { mine = a.address; }
      }
    }
    if (mine == null) return found;
    final p = mine.split('.');
    final base = '${p[0]}.${p[1]}.${p[2]}';
    Future<void> probe(int i) async {
      final ip = '$base.$i';
      try {
        final r = await http.get(Uri.parse('http://$ip:$kPort/hello')).timeout(const Duration(milliseconds: 900));
        final j = jsonDecode(r.body);
        if (j['app'] == 'MegaHubPlus') found.add(Pc(ip, '${j['pc']}'));
      } catch (_) {}
    }
    for (var start = 1; start < 255; start += 64) {
      await Future.wait([for (var i = start; i < start + 64 && i < 255; i++) probe(i)]);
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
}
