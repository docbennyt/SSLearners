import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin/login_screen.dart';
import 'home_screen.dart';
import 'onboarding/onboarding_screen.dart';
import 'data/settings_repository.dart';
import 'data/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: SteerSmartApp()));
}

class SteerSmartApp extends StatelessWidget {
  const SteerSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsRepo = SettingsRepository();
    return MaterialApp(
      title: 'Steer Smart',
      theme: ThemeData(
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: const Color(0xFF0057B8), // deep blue
          onPrimary: Colors.white,
          secondary: const Color(0xFF00A862), // green accent
          onSecondary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          background: Colors.white,
          onBackground: Colors.black,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        useMaterial3: true,
        textTheme: ThemeData.light().textTheme.copyWith(
              bodyLarge: const TextStyle(fontSize: 16),
              titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
      ),
      home: settingsRepo.onboardingCompleted ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}