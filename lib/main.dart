import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Baca token login tersimpan (tanpa jaringan). Validasi token & pemuatan
  // menu dari server dilakukan di SplashScreen.
  await AuthService.instance.init();
  runApp(const WartegApp());
}

class WartegApp extends StatelessWidget {
  const WartegApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warteg',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/main': (_) => const MainShell(),
      },
    );
  }
}
