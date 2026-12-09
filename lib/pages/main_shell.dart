import 'package:flutter/material.dart';

import 'about_page.dart';
import 'home_page.dart';
import 'market_page.dart';
import 'profile_page.dart';
import 'saved_page.dart';
import '../theme/colors.dart';

class MainShell extends StatelessWidget {
  final String userName;
  final String email;
  final int selectedTab;
  final Set<int> savedIds;
  final bool darkMode;
  final ValueChanged<int> onTabChanged;
  final ValueChanged<int> onSave;
  final ValueChanged<bool> onDarkModeChanged;
  final void Function(String, String) onProfileChanged;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    required this.userName,
    required this.email,
    required this.selectedTab,
    required this.savedIds,
    required this.darkMode,
    required this.onTabChanged,
    required this.onSave,
    required this.onDarkModeChanged,
    required this.onProfileChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(savedIds: savedIds, onSave: onSave, onTab: onTabChanged),
      const MarketPage(),
      SavedPage(
        savedIds: savedIds,
        onSave: onSave,
        onExplore: () => onTabChanged(0),
      ),
      const AboutPage(),
      ProfilePage(
        userName: userName,
        email: email,
        darkMode: darkMode,
        onDarkModeChanged: onDarkModeChanged,
        onProfileChanged: onProfileChanged,
        onLogout: onLogout,
        onTab: onTabChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 76,
        selectedIndex: selectedTab,
        onDestinationSelected: onTabChanged,
        backgroundColor: context.appSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: context.appMint,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: context.appAccent),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: context.appAccent),
            label: 'Pasar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark, color: context.appAccent),
            label: 'Tersimpan',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info, color: context.appAccent),
            label: 'Tentang',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: context.appAccent),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
