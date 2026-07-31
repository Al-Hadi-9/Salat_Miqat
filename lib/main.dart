import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(SalatMiqatApp(isLoggedIn: isLoggedIn));
}

class SalatMiqatApp extends StatelessWidget {
  final bool isLoggedIn;

  const SalatMiqatApp({
    super.key,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SalatMiqat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),

      initialRoute: isLoggedIn ? '/home' : '/login',

      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}