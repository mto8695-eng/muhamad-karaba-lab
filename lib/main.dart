import 'package:flutter/material.dart';
import 'screens/home_wiring_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/plc_lab_screen.dart';
import 'screens/vfd_lab_screen.dart';
import 'screens/wiring_canvas_screen.dart';

void main() => runApp(const MuhamadKarabaApp());

class MuhamadKarabaApp extends StatelessWidget {
  const MuhamadKarabaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'محەمەد کارەبا',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D253F),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: const RootNav(),
    );
  }
}

class RootNav extends StatefulWidget {
  const RootNav({super.key});

  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  int _index = 0;
  final _pages = const [
    WiringCanvasScreen(),
    VfdLabScreen(),
    PlcLabScreen(),
    HomeWiringScreen(),
    LearnScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: _pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFDCEBFF),
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.cable), label: 'کلاسیک'),
            NavigationDestination(icon: Icon(Icons.speed), label: 'VFD'),
            NavigationDestination(icon: Icon(Icons.developer_board), label: 'PLC'),
            NavigationDestination(icon: Icon(Icons.home), label: 'ماڵان'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'فێرکاری'),
          ],
        ),
      ),
    );
  }
}
