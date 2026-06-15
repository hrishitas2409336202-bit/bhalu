import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'providers/app_state_provider.dart';
import 'providers/sleep_provider.dart';
import 'providers/nutrition_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/community_provider.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/nav_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) {
          final provider = SleepProvider();
          // Seed mock biometric data for charts and HR ring on startup
          provider.generateMockBiometricData();
          return provider;
        }),
        ChangeNotifierProvider(create: (_) => NutritionProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ],
      child: const SleepEcosystemApp(),
    ),
  );
}

class SleepEcosystemApp extends StatelessWidget {
  const SleepEcosystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return MaterialApp(
      title: 'Ritz Sleep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => child!,
      home: appState.isLoggedIn
          ? (appState.isOnboardingCompleted ? const NavShell() : const WelcomeScreen())
          : const LoginScreen(),
    );
  }
}
