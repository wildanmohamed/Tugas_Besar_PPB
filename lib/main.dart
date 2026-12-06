import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'pages/auth_page.dart';
import 'pages/main_shell.dart';
import 'services/auth_service.dart';
import 'services/news_repository.dart';
import 'theme/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AuthService.instance.init();
  NewsRepository.instance.start();
  runApp(const PasarJabarApp());
}

class PasarJabarApp extends StatefulWidget {
  const PasarJabarApp({super.key});

  @override
  State<PasarJabarApp> createState() => _PasarJabarAppState();
}

class _PasarJabarAppState extends State<PasarJabarApp> {
  bool darkMode = false;
  int selectedTab = 0;
  final Set<int> savedIds = {};

  void toggleSaved(int id) {
    setState(() {
      if (!savedIds.add(id)) savedIds.remove(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PasarJabar',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF07834F),
          brightness: darkMode ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: darkMode ? darkPage : pageColor,
        appBarTheme: AppBarTheme(
          backgroundColor: darkMode ? darkSurface : Colors.white,
          foregroundColor: darkMode ? darkText : ink,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: AnimatedBuilder(
        animation: AuthService.instance,
        builder: (context, _) {
          final auth = AuthService.instance;
          if (auth.initializing) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = auth.user;
          if (user == null) return const AuthPage();

          return MainShell(
            userName: user.name,
            email: user.email,
            selectedTab: selectedTab,
            savedIds: savedIds,
            darkMode: darkMode,
            onTabChanged: (value) => setState(() => selectedTab = value),
            onSave: toggleSaved,
            onDarkModeChanged: (value) => setState(() => darkMode = value),
            onProfileChanged: (name, mail) => auth.updateName(name),
            onLogout: () {
              setState(() => selectedTab = 0);
              auth.logout();
            },
          );
        },
      ),
    );
  }
}
