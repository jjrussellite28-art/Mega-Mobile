import 'package:flutter/material.dart';

// Mega Hub + companion app: one app for Android phones, iPhones and tablets.
// This is the fresh starting point: three tabs (Remote, Games, Settings). Nothing is connected to the PC yet.
void main() => runApp(const MegaHubApp());

class MegaHubApp extends StatelessWidget {
  const MegaHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mega Hub +',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF070E19),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3FE0D0), brightness: Brightness.dark),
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

  static const _pages = <Widget>[
    _Placeholder(icon: Icons.settings_remote, title: 'Remote', text: 'Connect to your PC and play from here. Coming next.'),
    _Placeholder(icon: Icons.sports_esports, title: 'Games', text: 'Your PC games. Tap one to launch it on your PC or TV. Coming next.'),
    _Placeholder(icon: Icons.tune, title: 'Settings', text: 'Pairing, picture quality and updates. Coming next.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mega Hub +'), backgroundColor: const Color(0xFF0B1830)),
      body: SafeArea(child: _pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.settings_remote), label: 'Remote'),
          NavigationDestination(icon: Icon(Icons.sports_esports), label: 'Games'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const _Placeholder({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 72, color: const Color(0xFF3FE0D0)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ]),
      ),
    );
  }
}
