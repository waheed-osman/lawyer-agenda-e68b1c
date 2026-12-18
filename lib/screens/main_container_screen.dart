import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'home_screen.dart';
import 'sessions_screen.dart';
import 'cases_screen.dart';
import 'clients_screen.dart';

class MainContainerScreen extends StatefulWidget {
  const MainContainerScreen({super.key});

  @override
  State<MainContainerScreen> createState() => _MainContainerScreenState();
}

class _MainContainerScreenState extends State<MainContainerScreen> {
  int _currentIndex = 3; // الرئيسية الافتراضية

  final List<Widget> _screens = const [
    CasesScreen(),
    ClientsScreen(),
    SessionsScreen(),
    HomeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.mahoganyCard,
          selectedItemColor: AppTheme.primaryGold,
          unselectedItemColor: AppTheme.textMuted,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_shared_rounded),
              label: 'قضايا',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded),
              label: 'موكلون',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_note_rounded),
              label: 'الأجندة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'الرئيسية',
            ),
          ],
        ),
      ),
    );
  }
}
