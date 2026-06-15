import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import 'goal_setting_screen.dart';

/// Screen 1: Welcome & Onboarding — splash animation + 4-slide value proposition carousel.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  bool _showSplash = true;
  int _currentSlide = 0;
  late final PageController _pageController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  static const _slides = [
    _OnboardingSlide(
      icon: Icons.nightlight_round,
      iconColor: AppTheme.royalBlue,
      title: 'Track Your Sleep',
      description:
          'Clinical monitoring of deep sleep cycles, nightly wake episodes, and resting heart-rate variability (HRV).',
    ),
    _OnboardingSlide(
      icon: Icons.bar_chart_rounded,
      iconColor: AppTheme.brightCyan,
      title: 'Understand Patterns',
      description:
          'Detailed sleep efficiency graphs, sleep debt tracker, and correlations with your daily habits.',
    ),
    _OnboardingSlide(
      icon: Icons.auto_awesome,
      iconColor: AppTheme.amber,
      title: 'AI Coaching Insights',
      description:
          'Receive personalized recommendations designed to align with your circadian rhythm and recovery needs.',
    ),
    _OnboardingSlide(
      icon: Icons.emoji_events_rounded,
      iconColor: AppTheme.success,
      title: 'Build Habits & Win',
      description:
          'Monitor water, log caffeine, limit screen time, and earn achievements for consistency streaks.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Auto-transition from splash to onboarding
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _nextSlide() {
    if (_currentSlide < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToGoals();
    }
  }

  void _navigateToGoals() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GoalSettingScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 800),
        child: _showSplash ? _buildSplash() : _buildOnboarding(),
      ),
    );
  }

  Widget _buildSplash() {
    return Container(
      key: const ValueKey('splash'),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [Color(0xFF182245), AppTheme.deepNavy],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: child,
                );
              },
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: AppTheme.primaryGradient,
                  boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 30),
                ),
                child: const Icon(Icons.nightlight_round,
                    color: Colors.white, size: 48),
              ),
            ),
            const SizedBox(height: 28),
            Text('Sleep Ecosystem',
                style: AppTheme.displayLarge
                    .copyWith(fontSize: 28, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            Text('Advanced Human Optimization',
                style: AppTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboarding() {
    final activeSlide = _slides[_currentSlide];
    return Container(
      key: const ValueKey('onboarding'),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.0, -0.25),
          radius: 1.2,
          colors: [
            activeSlide.iconColor.withOpacity(0.12),
            const Color(0xFF0C101E),
            AppTheme.deepNavy,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'STEP ${_currentSlide + 1}/4',
                    style: AppTheme.labelBold
                        .copyWith(color: activeSlide.iconColor),
                  ),
                  TextButton(
                    onPressed: _navigateToGoals,
                    child: Text('Skip',
                        style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),

              // Carousel
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _currentSlide = i),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer glowing ring
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Container(
                                  width: 140 * _pulseAnimation.value,
                                  height: 140 * _pulseAnimation.value,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: slide.iconColor.withOpacity(0.12),
                                      width: 1,
                                    ),
                                    boxShadow: AppTheme.glowShadow(slide.iconColor, blur: 20 * _pulseAnimation.value),
                                  ),
                                );
                              },
                            ),
                            // Middle soft glass ring
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: slide.iconColor.withOpacity(0.06),
                                border: Border.all(
                                  color: slide.iconColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Inner core icon card
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    slide.iconColor.withOpacity(0.35),
                                    slide.iconColor.withOpacity(0.1),
                                  ],
                                ),
                                border: Border.all(
                                  color: slide.iconColor.withOpacity(0.5),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: slide.iconColor.withOpacity(0.2),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Icon(slide.icon, size: 40, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Text(slide.title,
                            style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.w800),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(slide.description,
                              style: AppTheme.bodyMedium,
                              textAlign: TextAlign.center),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Dot indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentSlide == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentSlide == i
                          ? activeSlide.iconColor
                          : AppTheme.textMuted.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),

              // CTA
              GradientButton(
                text:
                    _currentSlide == _slides.length - 1 ? 'Get Started' : 'Next',
                onPressed: _nextSlide,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _OnboardingSlide({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });
}
