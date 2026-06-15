import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../providers/sleep_provider.dart';
import '../widgets/gradient_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/nav_shell.dart';

/// Screen 4: HealthKit Permission — trust screen triggering native health data permission prompts.
class HealthPermissionScreen extends StatelessWidget {
  const HealthPermissionScreen({super.key});

  void _grantPermission(BuildContext context) {
    final appState = context.read<AppStateProvider>();
    appState.grantHealthPermission();
    appState.completeOnboarding();

    // Generate mock biometric data since we can't access real health services in debug
    context.read<SleepProvider>().generateMockBiometricData();

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const NavShell(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
      (_) => false,
    );
  }

  void _skipPermission(BuildContext context) {
    final appState = context.read<AppStateProvider>();
    appState.skipHealthPermission();

    context.read<SleepProvider>().generateMockBiometricData();

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const NavShell(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine platform-specific text
    String platformName;
    try {
      platformName = Platform.isIOS ? 'Apple Health' : 'Google Fit';
    } catch (_) {
      platformName = 'Health Services';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (Navigator.of(context).canPop())
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: Theme.of(context).textTheme.bodyMedium?.color),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              const Spacer(flex: 2),

              // Shield icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.royalBlue.withOpacity(0.12),
                  border: Border.all(
                      color: AppTheme.royalBlue.withOpacity(0.3), width: 2),
                ),
                child: const Icon(Icons.health_and_safety_rounded,
                    size: 48, color: AppTheme.royalBlue),
              ),
              const SizedBox(height: 32),

              Text(
                'Connect $platformName',
                style: AppTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Sleep Ecosystem needs access to your health data to provide accurate sleep stage analysis and heart rate monitoring.',
                  style: AppTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 36),

              // Permission detail cards
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPermissionRow(
                        Icons.nightlight_round, 'Sleep Analysis',
                        'Awake, light, deep, and REM stages'),
                    const Divider(color: AppTheme.dividerColor, height: 24),
                    _buildPermissionRow(
                        Icons.favorite_rounded, 'Heart Rate',
                        'Resting, active, and recovery HR'),
                    const Divider(color: AppTheme.dividerColor, height: 24),
                    _buildPermissionRow(
                        Icons.directions_walk_rounded, 'Activity',
                        'Steps, calories, and workout data'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Trust note
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_rounded,
                      size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Your data stays private and encrypted on device',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),

              const Spacer(flex: 3),

              GradientButton(
                text: 'Allow Health Access',
                icon: Icons.check_circle_rounded,
                onPressed: () => _grantPermission(context),
              ),
              const SizedBox(height: 12),
              OutlinedPillButton(
                text: 'Skip for Now',
                onPressed: () => _skipPermission(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.royalBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Icon(icon, color: AppTheme.royalBlue, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: AppTheme.bodyLarge
                      .copyWith(fontWeight: FontWeight.w600)),
              Text(subtitle, style: AppTheme.bodySmall),
            ],
          ),
        ),
        const Icon(Icons.check_circle_outline_rounded,
            color: AppTheme.success, size: 20),
      ],
    );
  }
}
