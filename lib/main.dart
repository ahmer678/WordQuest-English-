import 'package:flutter/material.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'screens/home_screen.dart';
import 'screens/packs_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/speaking_screen.dart';
import 'services/premium_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumService.instance.load();
  try {
    await MobileAds.instance.initialize();
  } catch (_) {
    // Ads are optional. The app must keep working offline and with no ads.
  }
  runApp(const WordQuestApp());
}

class WordQuestApp extends StatelessWidget {
  const WordQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parluma',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const MainNav(),
    );
  }
}

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    PacksScreen(),
    SpeakingScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepOrange,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Packs'),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'Speak'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Progress'),
        ],
      ),
    );
  }
}
