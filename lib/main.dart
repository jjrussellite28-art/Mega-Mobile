import 'package:flutter/material.dart';

import 'connect.dart';
import 'remote.dart';
import 'screens.dart';
import 'theme.dart';

// Mega Mobile: the companion app for Mega Hub + (one app for Android and Apple).
void main() => runApp(const MegaMobile());

class MegaMobile extends StatelessWidget {
  const MegaMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mega Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Neon.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: Neon.teal, brightness: Brightness.dark),
        fontFamily: 'Roboto',
      ),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const ConnectPage(),
      const SoonPage(icon: Icons.sports_esports_rounded, title: 'Games', text: 'Your PC games here. Tap one to launch it on your PC or TV.'),
      const RemotePage(),
      const ScreensPage(),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: Neon.backdrop),
        child: SafeArea(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]))),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xE60B1830), border: Border(top: BorderSide(color: Color(0x338BC4FF)))),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0x333FE0D0),
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.wifi_tethering_rounded), label: 'Connect'),
            NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'Games'),
            NavigationDestination(icon: Icon(Icons.cast_connected_rounded), label: 'Remote'),
            NavigationDestination(icon: Icon(Icons.monitor_rounded), label: 'Screens'),
          ],
        ),
      ),
    );
  }
}

class SoonPage extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const SoonPage({super.key, required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Glass(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 64, color: Neon.teal),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Color(0xCCFFFFFF))),
            const SizedBox(height: 14),
            const Text('Coming soon', style: TextStyle(color: Neon.teal, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
