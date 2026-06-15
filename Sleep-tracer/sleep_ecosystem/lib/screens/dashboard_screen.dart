import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../providers/sleep_provider.dart';
import '../providers/app_state_provider.dart';
import '../providers/workout_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/sleep_score_ring.dart';
import 'workout_strain_screen.dart';
import 'workout_schedule_screen.dart';
import 'ai_sleep_coach_screen.dart';
import 'nutrition_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  bool _caffeineLogged = false;
  bool _exerciseLogged = false;
  bool _screenTimeSet = false;
  bool _meditationLogged = false;
  bool _waterLogged = false;

  late AnimationController _headerController;
  late AnimationController _cardsController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _cardsFade;
  late Animation<Offset> _cardsSlide;

  final List<String> _insights = [
    'Your deep sleep increased by 15% after yesterday\'s morning run.',
    'Caffeine after 4 PM reduced your deep sleep by 22 minutes.',
    'HRV trend is improving — you\'re in recovery mode today.',
    'Consistent sleep schedule boosted your score by 8 points this week.',
  ];
  int _currentInsight = 0;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _cardsController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _headerFade = CurvedAnimation(
        parent: _headerController, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _headerController, curve: Curves.easeOutCubic));
    _cardsFade = CurvedAnimation(
        parent: _cardsController, curve: Curves.easeOut);
    _cardsSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _cardsController, curve: Curves.easeOutCubic));

    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 200),
        () => _cardsController.forward());

    // Rotate insight every 5 seconds
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (!mounted) return false;
      setState(() =>
          _currentInsight = (_currentInsight + 1) % _insights.length);
      return true;
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final sleepProv = context.watch<SleepProvider>();
    final appState = context.watch<AppStateProvider>();
    final workoutProv = context.watch<WorkoutProvider>();
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    final name = appState.profile.name.isNotEmpty ? appState.profile.name : 'Ritz';
    final latestLog = sleepProv.logs.isNotEmpty ? sleepProv.logs.last : null;
    final totalHours = latestLog?.hours ?? 7.2;
    final totalH = totalHours.floor();
    final totalM = ((totalHours - totalH) * 60).round();

    int deepMinutes = 130, remMinutes = 105,
        lightMinutes = 208, awakeMinutes = 22;
    for (final pt in sleepProv.stageTimeline) {
      switch (pt.stage.name) {
        case 'deep': deepMinutes += 30; break;
        case 'rem': remMinutes += 30; break;
        case 'light': lightMinutes += 30; break;
        case 'awake': awakeMinutes += 30; break;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Subtle background gradient mesh
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.royalBlue.withOpacity(0.07),
                    blurRadius: 120,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  isTablet ? 28 : 20, 16, isTablet ? 28 : 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── HEADER ─────────────────────────────────────────
                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/ritz_logo.png',
                                width: 40,
                                height: 40,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                              const SizedBox(width: 10),
                              ShaderMask(
                                shaderCallback: (b) =>
                                    AppTheme.primaryGradient.createShader(b),
                                child: Text('Ritz Sleep',
                                    style: AppTheme.titleMedium.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.4,
                                    )),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              // Date chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: context.surface,
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusFull),
                                  border: Border.all(
                                      color: context.border),
                                ),
                                child: Text(
                                  _formatDate(),
                                  style: context.bodySmall.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => context
                                    .read<AppStateProvider>()
                                    .setTabIndex(3),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: context.surface,
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusSm),
                                    border: Border.all(
                                        color: context.border),
                                  ),
                                  child: Icon(Icons.settings_outlined,
                                      size: 18,
                                      color: context.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── MAIN SLEEP CARD ─────────────────────────────────
                  FadeTransition(
                    opacity: _cardsFade,
                    child: SlideTransition(
                      position: _cardsSlide,
                      child: GlassCard(
                        glowColor: AppTheme.royalBlue,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Greeting row
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _greeting,
                                      style: context.bodyLarge.copyWith(
                                          color: context.textSecondary),
                                    ),
                                    ShaderMask(
                                      shaderCallback: (b) => AppTheme
                                          .primaryGradient
                                          .createShader(b),
                                      child: Text(
                                        name,
                                        style:
                                            AppTheme.headlineMedium.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // Watch synced + streak badges
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _Badge(
                                      icon: Icons.watch_rounded,
                                      label: 'Synced',
                                      color: AppTheme.royalBlue,
                                    ),
                                    const SizedBox(height: 6),
                                    _Badge(
                                      icon: Icons.local_fire_department_rounded,
                                      label: '7-day streak',
                                      color: AppTheme.amber,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),

                            // Multi-ring score — centered, responsive size
                            Center(
                              child: SleepScoreRing(
                                score: sleepProv.sleepScore,
                                size: isTablet ? 240 : 210,
                                recoveryScore: 74,
                                readinessScore: 80,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Ring legend
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _RingLegend(
                                    color: AppTheme.royalBlue,
                                    label: 'Sleep'),
                                const SizedBox(width: 16),
                                _RingLegend(
                                    color: AppTheme.purple,
                                    label: 'Recovery'),
                                const SizedBox(width: 16),
                                _RingLegend(
                                    color: AppTheme.success,
                                    label: 'Readiness'),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // ─── STATS GRID ─────────────────────────────
                            isTablet
                                ? _buildStatsRow6(
                                    totalH, totalM, deepMinutes,
                                    remMinutes)
                                : Column(
                                    children: [
                                      _buildStatsRow3(totalH, totalM,
                                          deepMinutes, remMinutes),
                                      const SizedBox(height: 14),
                                      _buildStatsRow3b(),
                                    ],
                                  ),
                            const SizedBox(height: 24),

                            // ─── BIOMETRIC SPARKLINE CARDS ──────────────
                            Text('BIOMETRICS',
                                style: AppTheme.labelBold),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _BiometricCard(
                                    label: 'HEART RATE',
                                    value: '${sleepProv.latestHR?.avgHR ?? 62}',
                                    unit: 'bpm',
                                    color: AppTheme.danger,
                                    icon: Icons.favorite_rounded,
                                    data: _generateHRData(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _BiometricCard(
                                    label: 'HRV',
                                    value: '72',
                                    unit: 'ms',
                                    color: AppTheme.brightCyan,
                                    icon: Icons.show_chart_rounded,
                                    data: _generateHRVData(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _BiometricCard(
                                    label: 'SpO₂',
                                    value: '98',
                                    unit: '%',
                                    color: AppTheme.royalBlue,
                                    icon: Icons.air_rounded,
                                    data: _generateSpO2Data(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // ─── LIFESTYLE FACTORS ──────────────────────
                            Text('LIFESTYLE FACTORS',
                                style: AppTheme.labelBold),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _LifestyleChip(
                                  icon: Icons.coffee_rounded,
                                  label: 'Caffeine',
                                  sublabel: sleepProv.habits.caffeine == 0
                                      ? 'Log Cup'
                                      : '${sleepProv.habits.caffeine} ${sleepProv.habits.caffeine == 1 ? 'cup' : 'cups'}',
                                  isActive: sleepProv.habits.caffeine > 0,
                                  color: AppTheme.amber,
                                  onTap: () => sleepProv.logCaffeineCup(),
                                ),
                                _LifestyleChip(
                                  icon: Icons.directions_run_rounded,
                                  label: 'Exercise',
                                  sublabel: sleepProv.habits.exercise ? 'Active' : 'Off',
                                  isActive: sleepProv.habits.exercise,
                                  color: AppTheme.brightCyan,
                                  onTap: () => sleepProv.toggleExercise(),
                                ),
                                _LifestyleChip(
                                  icon: Icons.phone_android_rounded,
                                  label: 'Screen Time',
                                  sublabel: _screenTimeSet ? 'Protected' : 'Off',
                                  isActive: _screenTimeSet,
                                  color: AppTheme.purple,
                                  onTap: () => setState(() => _screenTimeSet = !_screenTimeSet),
                                ),
                                _LifestyleChip(
                                  icon: Icons.self_improvement_rounded,
                                  label: 'Meditated',
                                  sublabel: sleepProv.habits.meditated ? 'Completed' : 'Off',
                                  isActive: sleepProv.habits.meditated,
                                  color: AppTheme.pink,
                                  onTap: () => sleepProv.toggleMeditation(),
                                ),
                                _LifestyleChip(
                                  icon: Icons.water_drop_rounded,
                                  label: 'Hydrated',
                                  sublabel: sleepProv.habits.water == 0
                                      ? 'Log Water'
                                      : '${sleepProv.habits.water} ml',
                                  isActive: sleepProv.habits.water > 0,
                                  color: AppTheme.royalBlue,
                                  onTap: () => sleepProv.logWaterIntake(250),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // ─── AI INSIGHT ROTATING CARD ────────────────
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 500),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(opacity: anim, child: child),
                              child: Container(
                                key: ValueKey(_currentInsight),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.royalBlue.withOpacity(0.08),
                                      AppTheme.brightCyan.withOpacity(0.04),
                                    ],
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusSm),
                                  border: Border.all(
                                    color: AppTheme.royalBlue.withOpacity(0.18),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.primaryGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                          Icons.auto_awesome_rounded,
                                          color: Colors.white,
                                          size: 13),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('AI INSIGHT',
                                              style: AppTheme.labelBold
                                                  .copyWith(
                                                color: AppTheme.brightCyan,
                                                fontSize: 9,
                                                letterSpacing: 1.5,
                                              )),
                                          const SizedBox(height: 4),
                                          Text(
                                            _insights[_currentInsight],
                                             style: context.bodyMedium
                                                 .copyWith(
                                               color: context.textPrimary,
                                               height: 1.5,
                                             ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // AI Coach Quick Launch Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AISleepCoachScreen()),
                                ),
                                icon: const Icon(Icons.auto_awesome_rounded, color: AppTheme.brightCyan, size: 18),
                                label: const Text('Chat with AI Sleep Coach',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    )),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  side: const BorderSide(color: AppTheme.royalBlue, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Wind Down CTA button
                            SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusFull),
                                  boxShadow: AppTheme.glowShadow(
                                      AppTheme.royalBlue, blur: 22),
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () => context
                                      .read<AppStateProvider>()
                                      .setTabIndex(1),
                                  icon: const Icon(Icons.bedtime_rounded,
                                      color: Colors.white, size: 18),
                                  label: const Text('Begin Wind Down',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      )),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusFull),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ─── DAILY REFLECTION ────────────────────────────────
                  FadeTransition(
                    opacity: _cardsFade,
                    child: GlassCard(
                      glowColor: AppTheme.amber,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.amber.withOpacity(0.12),
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: const Icon(Icons.format_quote_rounded,
                                color: AppTheme.amber, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('DAILY REFLECTION',
                                    style: AppTheme.labelBold
                                        .copyWith(color: AppTheme.amber)),
                                const SizedBox(height: 6),
                                Text(
                                  '"Sleep is the best meditation."',
                                  style: context.bodyLarge.copyWith(
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary.withOpacity(0.95),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('— Dalai Lama',
                                    style: context.bodySmall
                                        .copyWith(color: context.textMuted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ─── QUICK ACTIONS ───────────────────────────────────
                  Text('QUICK ACTIONS', style: AppTheme.labelBold),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.fitness_center_rounded,
                          label: 'Workout',
                          sublabel: 'Strain',
                          color: AppTheme.brightCyan,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const WorkoutStrainScreen())),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.calendar_month_rounded,
                          label: 'Schedule',
                          sublabel: 'Plan',
                          color: AppTheme.purple,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const WorkoutScheduleScreen())),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.donut_large_rounded,
                          label: 'Nutrition',
                          sublabel: 'Macros',
                          color: AppTheme.royalBlue,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const NutritionScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.lightbulb_rounded,
                          label: 'Insights',
                          sublabel: 'Sleep',
                          color: AppTheme.amber,
                          onTap: () => context
                              .read<AppStateProvider>()
                              .setTabIndex(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.auto_awesome_rounded,
                          label: 'AI Coach',
                          sublabel: 'Chat',
                          color: AppTheme.brightCyan,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const AISleepCoachScreen())),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow3(
      int totalH, int totalM, int deepMinutes, int remMinutes) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatColumn(label: 'TOTAL', value: '${totalH}h ${totalM}m'),
        _VertDivider(),
        _StatColumn(
          label: 'DEEP',
          value: '${deepMinutes ~/ 60}h ${deepMinutes % 60}m',
          valueColor: AppTheme.royalBlue,
        ),
        _VertDivider(),
        _StatColumn(
          label: 'REM',
          value: '${remMinutes ~/ 60}h ${remMinutes % 60}m',
          valueColor: AppTheme.brightCyan,
        ),
      ],
    );
  }

  Widget _buildStatsRow3b() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatColumn(
            label: 'CONSISTENCY', value: '94%', valueColor: AppTheme.success),
        _VertDivider(),
        _StatColumn(
            label: 'HRV',
            value: '72 ms',
            valueColor: AppTheme.royalBlue),
        _VertDivider(),
        _StatColumn(
            label: 'EFFICIENCY', value: '88%', valueColor: AppTheme.brightCyan),
      ],
    );
  }

  Widget _buildStatsRow6(
      int totalH, int totalM, int deepMinutes, int remMinutes) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatColumn(label: 'TOTAL', value: '${totalH}h ${totalM}m'),
        _VertDivider(),
        _StatColumn(
            label: 'DEEP',
            value: '${deepMinutes ~/ 60}h ${deepMinutes % 60}m',
            valueColor: AppTheme.royalBlue),
        _VertDivider(),
        _StatColumn(
            label: 'REM',
            value: '${remMinutes ~/ 60}h ${remMinutes % 60}m',
            valueColor: AppTheme.brightCyan),
        _VertDivider(),
        _StatColumn(
            label: 'CONSISTENCY', value: '94%', valueColor: AppTheme.success),
        _VertDivider(),
        _StatColumn(
            label: 'HRV', value: '72 ms', valueColor: AppTheme.royalBlue),
        _VertDivider(),
        _StatColumn(
            label: 'EFFICIENCY', value: '88%', valueColor: AppTheme.brightCyan),
      ],
    );
  }

  String _formatDate() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  List<FlSpot> _generateHRData() {
    final r = Random(1);
    return List.generate(
        8, (i) => FlSpot(i.toDouble(), 58 + r.nextDouble() * 14));
  }

  List<FlSpot> _generateHRVData() {
    final r = Random(2);
    return List.generate(
        8, (i) => FlSpot(i.toDouble(), 65 + r.nextDouble() * 20));
  }

  List<FlSpot> _generateSpO2Data() {
    final r = Random(3);
    return List.generate(
        8, (i) => FlSpot(i.toDouble(), 96 + r.nextDouble() * 3));
  }
}

// ─── SUBWIDGETS ──────────────────────────────────────────────────────────────

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatColumn({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: AppTheme.labelBold
                .copyWith(fontSize: 8.5, color: context.textMuted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.metricValue.copyWith(
            fontSize: 14,
            color: valueColor ?? context.textPrimary,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 38, color: AppTheme.glassBorder);
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: AppTheme.labelBold.copyWith(
                  color: color, fontSize: 8.5, letterSpacing: 0)),
        ],
      ),
    );
  }
}

class _RingLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _RingLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.5), blurRadius: 4)
            ],
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style:
                AppTheme.bodySmall.copyWith(fontSize: 9.5)),
      ],
    );
  }
}

class _BiometricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;
  final IconData icon;
  final List<FlSpot> data;

  const _BiometricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label,
                    style: AppTheme.labelBold
                        .copyWith(color: color, fontSize: 7.5),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: AppTheme.metricValue.copyWith(
                      fontSize: 20, color: context.textPrimary, height: 1)),
              const SizedBox(width: 2),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(unit,
                    style: context.bodySmall
                        .copyWith(fontSize: 9, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: LineChart(
              LineChartData(
                minY: data.map((s) => s.y).reduce(min) - 2,
                maxY: data.map((s) => s.y).reduce(max) + 2,
                lineBarsData: [
                  LineChartBarData(
                    spots: data,
                    isCurved: true,
                    curveSmoothness: 0.5,
                    color: color,
                    barWidth: 1.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          color.withOpacity(0.2),
                          color.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LifestyleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sublabel;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _LifestyleChip({
    required this.icon,
    required this.label,
    this.sublabel,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.08) : AppTheme.cardDark.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color.withOpacity(0.4) : AppTheme.glassBorder,
            width: isActive ? 1.2 : 1.0,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                      color: color.withOpacity(0.12),
                      blurRadius: 12,
                      spreadRadius: -2)
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isActive ? color.withOpacity(0.15) : AppTheme.glassBorder,
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 16,
                  color: isActive ? color : context.textMuted),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.bodySmall.copyWith(
                    color: isActive ? Colors.white : context.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                if (sublabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sublabel!,
                      style: context.bodySmall.copyWith(
                        color: isActive ? color : context.textMuted,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: color.withOpacity(0.22)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: context.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                    fontSize: 12)),
            Text(sublabel,
                style: context.bodySmall.copyWith(
                    color: context.textMuted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
