import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../widgets/gradient_button.dart';
import 'baseline_metrics_screen.dart';

class GoalSettingScreen extends StatefulWidget {
  const GoalSettingScreen({super.key});

  @override
  State<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends State<GoalSettingScreen>
    with TickerProviderStateMixin {
  String _selectedGoal = 'general';
  bool _trackSleep = true;
  bool _trackVitals = false;
  bool _trackBmi = false;
  double _targetHours = 8.0;
  String _selectedBedtime = '22:30';

  late AnimationController _entryController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _pulseAnim;

  static const _bedtimeOptions = [
    '21:00', '21:30', '22:00', '22:30', '23:00', '23:30',
  ];

  static const _goalCards = [
    _GoalOption(
      id: 'general',
      icon: Icons.bedtime_rounded,
      label: 'Standard\nSleep',
      sublabel: 'Balanced cycle',
      color: AppTheme.royalBlue,
    ),
    _GoalOption(
      id: 'hrv',
      icon: Icons.favorite_rounded,
      label: 'HRV\nRecovery',
      sublabel: 'Heart health',
      color: AppTheme.danger,
    ),
    _GoalOption(
      id: 'habits',
      icon: Icons.check_circle_rounded,
      label: 'Habits &\nTones',
      sublabel: 'Routine building',
      color: AppTheme.success,
    ),
    _GoalOption(
      id: 'morning',
      icon: Icons.wb_sunny_rounded,
      label: 'Early\nRiser',
      sublabel: 'Peak morning',
      color: AppTheme.amber,
    ),
  ];

  static const _modules = [
    _Module(
      id: 'sleep',
      icon: Icons.nightlight_round,
      label: 'Sleep Quality Analysis',
      sublabel: 'Stages, efficiency & score',
      color: AppTheme.royalBlue,
    ),
    _Module(
      id: 'vitals',
      icon: Icons.monitor_heart_rounded,
      label: 'Heart Rate & Vitals',
      sublabel: 'HRV, SpO₂, resting HR',
      color: AppTheme.danger,
    ),
    _Module(
      id: 'bmi',
      icon: Icons.fitness_center_rounded,
      label: 'Body Mass Index',
      sublabel: 'Weight & composition',
      color: AppTheme.brightCyan,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnim = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _confirmGoals() {
    HapticFeedback.mediumImpact();
    final appState = context.read<AppStateProvider>();
    appState.updateGoals(appState.profile.goals.copyWith(
      sleepTarget: _targetHours,
      targetBedtime: _selectedBedtime,
      trackSleep: _trackSleep,
      trackVitals: _trackVitals,
      trackBmi: _trackBmi,
      sleepGoalType: _selectedGoal,
    ));
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const BaselineMetricsScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  String _computeWakeTime() {
    final parts = _selectedBedtime.split(':');
    final bedHour = int.parse(parts[0]);
    final bedMinute = int.parse(parts[1]);
    final totalWake = (bedHour * 60 + bedMinute + (_targetHours * 60).round()) % 1440;
    final wh = totalWake ~/ 60;
    final wm = totalWake % 60;
    final displayH = wh == 0 ? 12 : (wh > 12 ? wh - 12 : wh);
    final period = wh >= 12 && wh < 24 ? 'PM' : 'AM';
    return '${displayH.toString().padLeft(2, '0')}:${wm.toString().padLeft(2, '0')} $period';
  }

  bool _isTracked(String id) {
    if (id == 'sleep') return _trackSleep;
    if (id == 'vitals') return _trackVitals;
    if (id == 'bmi') return _trackBmi;
    return false;
  }

  void _toggleModule(String id, bool val) {
    setState(() {
      if (id == 'sleep') _trackSleep = val;
      if (id == 'vitals') _trackVitals = val;
      if (id == 'bmi') _trackBmi = val;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background ambient blobs
          Positioned(
            top: -80, right: -80,
            child: _AmbientBlob(color: AppTheme.royalBlue, size: 300, opacity: 0.07),
          ),
          Positioned(
            bottom: 100, left: -60,
            child: _AmbientBlob(color: AppTheme.purple, size: 220, opacity: 0.05),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isTablet ? 32 : 20, 16, isTablet ? 32 : 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (Navigator.of(context).canPop())
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: IconButton(
                            icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      // ─── HEADER ──────────────────────────────────────
                      _SectionHeader(
                        step: '02',
                        title: 'Personalize Goals',
                        subtitle: 'Choose metrics to prioritize for AI coach calibration',
                      ),
                      const SizedBox(height: 28),

                      // ─── FOCUS AREA ───────────────────────────────────
                      _LabelRow(label: 'FOCUS AREA', icon: Icons.track_changes_rounded),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 4 : 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: isTablet ? 1.05 : 0.9,
                        ),
                        itemCount: _goalCards.length,
                        itemBuilder: (_, i) {
                          final goal = _goalCards[i];
                          final isSelected = _selectedGoal == goal.id;
                          return _GoalCard(
                            goal: goal,
                            isSelected: isSelected,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _selectedGoal = goal.id);
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),

                      // ─── TRACKING MODULES ─────────────────────────────
                      _LabelRow(label: 'TRACKING MODULES', icon: Icons.sensors_rounded),
                      const SizedBox(height: 12),
                      ..._modules.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ModuleToggle(
                          module: m,
                          isActive: _isTracked(m.id),
                          onChanged: (v) => _toggleModule(m.id, v),
                        ),
                      )),
                      const SizedBox(height: 20),

                      // ─── CIRCADIAN PLANNER ────────────────────────────
                      _LabelRow(label: 'CIRCADIAN SCHEDULE PLANNER', icon: Icons.schedule_rounded),
                      const SizedBox(height: 12),
                      _CircadianCard(
                        wakeTime: _computeWakeTime(),
                        targetHours: _targetHours,
                        pulseAnim: _pulseAnim,
                      ),
                      const SizedBox(height: 24),

                      // ─── SLEEP DURATION SLIDER ─────────────────────────
                      _LabelRow(label: 'TARGET SLEEP DURATION', icon: Icons.timelapse_rounded),
                      const SizedBox(height: 16),
                      _SleepSlider(
                        hours: _targetHours,
                        onChanged: (v) => setState(() => _targetHours = v),
                      ),
                      const SizedBox(height: 24),

                      // ─── BEDTIME SELECTOR ─────────────────────────────
                      _LabelRow(label: 'TARGET BEDTIME', icon: Icons.dark_mode_rounded),
                      const SizedBox(height: 12),
                      _BedtimePicker(
                        options: _bedtimeOptions,
                        selected: _selectedBedtime,
                        onSelect: (t) => setState(() => _selectedBedtime = t),
                      ),
                      const SizedBox(height: 36),

                      // ─── CTA ───────────────────────────────────────────
                      GradientButton(
                        text: 'Confirm Goals & Continue',
                        onPressed: _confirmGoals,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SUBWIDGETS ──────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Text(
                'STEP $step',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ShaderMask(
          shaderCallback: (b) => AppTheme.primaryGradient.createShader(b),
          child: Text(
            title,
            style: AppTheme.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 26,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: AppTheme.bodyMedium),
      ],
    );
  }
}

class _LabelRow extends StatelessWidget {
  final String label;
  final IconData icon;

  const _LabelRow({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.brightCyan),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.labelBold),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  final _GoalOption goal;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.goal,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? goal.color.withOpacity(0.12)
              : const Color(0xFF111827).withOpacity(0.7),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? goal.color : AppTheme.glassBorder,
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: goal.color.withOpacity(0.25),
                    blurRadius: 18,
                    spreadRadius: -2,
                  )
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: goal.color.withOpacity(isSelected ? 0.2 : 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(goal.icon, color: goal.color, size: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    goal.label,
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    goal.sublabel,
                    style: AppTheme.bodySmall.copyWith(
                      fontSize: 9,
                      color: isSelected ? goal.color : AppTheme.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: 20,
                      height: 3,
                      decoration: BoxDecoration(
                        color: goal.color,
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(color: goal.color.withOpacity(0.5), blurRadius: 6)
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleToggle extends StatelessWidget {
  final _Module module;
  final bool isActive;
  final ValueChanged<bool> onChanged;

  const _ModuleToggle({
    required this.module,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: isActive
            ? module.color.withOpacity(0.07)
            : const Color(0xFF111827).withOpacity(0.6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isActive ? module.color.withOpacity(0.35) : AppTheme.glassBorder,
          width: isActive ? 1.2 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: module.color.withOpacity(isActive ? 0.18 : 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(module.icon, color: module.color, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.label,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        module.sublabel,
                        style: AppTheme.bodySmall.copyWith(
                          fontSize: 10,
                          color: isActive ? module.color : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: isActive,
                    onChanged: (v) {
                      HapticFeedback.lightImpact();
                      onChanged(v);
                    },
                    activeColor: Colors.white,
                    activeTrackColor: module.color,
                    inactiveThumbColor: AppTheme.textMuted,
                    inactiveTrackColor: context.surface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircadianCard extends StatelessWidget {
  final String wakeTime;
  final double targetHours;
  final Animation<double> pulseAnim;

  const _CircadianCard({
    required this.wakeTime,
    required this.targetHours,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    final cycles = targetHours / 1.5;
    final fullCycles = cycles.floor();
    final isIdealCycle = (cycles - cycles.round()).abs() < 0.15;
    final deepEst = (targetHours * 0.20);
    final remEst = (targetHours * 0.25);
    final lightEst = (targetHours * 0.45);
    final qualityScore = (cycles * 18).clamp(60, 100).round();

    // Stage proportions for breakdown bar
    final total = deepEst + remEst + lightEst;
    final deepFrac = deepEst / total;
    final remFrac = remEst / total;
    final lightFrac = lightEst / total;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.royalBlue.withOpacity(0.06),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.royalBlue.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              // ── Top header row ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: pulseAnim,
                      builder: (_, __) {
                        return SizedBox(
                          width: 110,
                          height: 110,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer glow
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.royalBlue.withOpacity(0.28 * pulseAnim.value),
                                      blurRadius: 24,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              // Dark fill so text is always readable
                              Container(
                                width: 92,
                                height: 92,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF0D1B2A),
                                ),
                              ),
                              // Progress ring on top of dark fill
                              SizedBox(
                                width: 110,
                                height: 110,
                                child: CircularProgressIndicator(
                                  value: targetHours / 12.0,
                                  strokeWidth: 7,
                                  color: AppTheme.brightCyan,
                                  backgroundColor: AppTheme.royalBlue.withOpacity(0.2),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              // Icon + hours text — always on top
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.nightlight_round, color: Colors.white, size: 22),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${targetHours.toStringAsFixed(1)}h',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      color: AppTheme.brightCyan,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ESTIMATED WAKE TIME',
                            style: AppTheme.labelBold.copyWith(
                              color: AppTheme.textMuted,
                              fontSize: 8,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          ShaderMask(
                            shaderCallback: (b) => AppTheme.primaryGradient.createShader(b),
                            child: Text(
                              wakeTime,
                              style: AppTheme.headlineMedium.copyWith(
                                fontSize: 22,
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isIdealCycle ? AppTheme.success : AppTheme.warning,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isIdealCycle ? AppTheme.success : AppTheme.warning).withOpacity(0.7),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isIdealCycle ? 'Optimal wake window ✓' : 'Mid-cycle waking risk',
                                  style: AppTheme.bodySmall.copyWith(
                                    color: isIdealCycle ? AppTheme.success : AppTheme.warning,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Quality score badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.success.withOpacity(0.2)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$qualityScore',
                            style: AppTheme.metricValue.copyWith(
                              fontSize: 20,
                              color: AppTheme.success,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Quality',
                            style: AppTheme.bodySmall.copyWith(
                              fontSize: 8,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Visual sleep cycle timeline ───────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SLEEP CYCLE TIMELINE  •  ${fullCycles} Complete Cycles',
                      style: AppTheme.labelBold.copyWith(
                        fontSize: 8.5,
                        color: AppTheme.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Cycle arcs row
                    SizedBox(
                      height: 42,
                      child: Row(
                        children: List.generate(6, (i) {
                          final isFull = i < fullCycles;
                          final isPartial = i == fullCycles && !isIdealCycle;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i < 5 ? 4 : 0),
                              child: CustomPaint(
                                painter: _CycleArcPainter(
                                  active: isFull,
                                  partial: isPartial,
                                  cycleIndex: i,
                                  borderColor: context.border,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Time labels below arcs
                    Row(
                      children: List.generate(6, (i) {
                        // Calculate the time for this cycle position
                        final parts = '22:30'.split(':'); // default, OK
                        return Expanded(
                          child: Text(
                            'C${i + 1}',
                            textAlign: TextAlign.center,
                            style: AppTheme.bodySmall.copyWith(
                              fontSize: 8,
                              color: i < fullCycles
                                  ? AppTheme.brightCyan
                                  : AppTheme.textMuted.withOpacity(0.4),
                              fontWeight: i < fullCycles ? FontWeight.w700 : FontWeight.w400,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Stage breakdown bar ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STAGE BREAKDOWN',
                      style: AppTheme.labelBold.copyWith(
                        fontSize: 8.5,
                        color: AppTheme.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Row(
                        children: [
                          Expanded(
                            flex: (deepFrac * 100).round(),
                            child: Container(
                              height: 10,
                              color: AppTheme.royalBlue,
                            ),
                          ),
                          Expanded(
                            flex: (remFrac * 100).round(),
                            child: Container(
                              height: 10,
                              color: AppTheme.brightCyan,
                            ),
                          ),
                          Expanded(
                            flex: (lightFrac * 100).round(),
                            child: Container(
                              height: 10,
                              color: AppTheme.purple.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StageLabel('DEEP', '${deepEst.toStringAsFixed(1)}h', AppTheme.royalBlue),
                        _StageLabel('REM', '${remEst.toStringAsFixed(1)}h', AppTheme.brightCyan),
                        _StageLabel('LIGHT', '${lightEst.toStringAsFixed(1)}h', AppTheme.purple),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Bottom metrics row ─────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: context.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: context.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircadianMetric(
                      label: 'Cycles',
                      value: '${fullCycles} / 6',
                      icon: Icons.autorenew_rounded,
                      color: AppTheme.royalBlue,
                    ),
                    _CircadianMetric(
                      label: 'Alignment',
                      value: isIdealCycle ? 'Perfect' : 'Adjust',
                      icon: Icons.align_vertical_center_rounded,
                      color: isIdealCycle ? AppTheme.success : AppTheme.warning,
                    ),
                    _CircadianMetric(
                      label: 'Score',
                      value: '$qualityScore%',
                      icon: Icons.offline_bolt_outlined,
                      color: AppTheme.success,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageLabel extends StatelessWidget {
  final String stage;
  final String time;
  final Color color;
  const _StageLabel(this.stage, this.time, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text('$stage  $time', style: AppTheme.bodySmall.copyWith(fontSize: 9.5, color: AppTheme.textSecondary)),
      ],
    );
  }
}

/// Custom painter that draws a sleep cycle arc
class _CycleArcPainter extends CustomPainter {
  final bool active;
  final bool partial;
  final int cycleIndex;
  final Color borderColor;

  _CycleArcPainter({
    required this.active,
    required this.partial,
    required this.cycleIndex,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppTheme.royalBlue,
      AppTheme.brightCyan,
      AppTheme.purple,
      AppTheme.success,
      AppTheme.amber,
      AppTheme.pink,
    ];
    final c = colors[cycleIndex % colors.length];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = active ? c : c.withOpacity(0.18);

    if (active || partial) {
      // Draw gradient-like multi-segment arc
      final rect = Rect.fromLTWH(2, 2, size.width - 4, (size.height - 4) * 2);
      canvas.drawArc(rect, pi, partial ? pi * 0.55 : pi, false, paint);

      if (active) {
        // glow
        final glowPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
          ..color = c.withOpacity(0.3);
        canvas.drawArc(rect, pi, pi, false, glowPaint);

        // dot at peak
        final dotPaint = Paint()..color = c;
        canvas.drawCircle(Offset(size.width / 2, 2), 3.5, dotPaint);
      }
    } else {
      // Inactive: draw dashed arc outline
      final dashPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = borderColor;
      final rect = Rect.fromLTWH(2, 2, size.width - 4, (size.height - 4) * 2);
      canvas.drawArc(rect, pi, pi, false, dashPaint);
    }
  }

  @override
  bool shouldRepaint(_CycleArcPainter old) =>
      old.active != active || old.partial != partial;
}

class _CircadianMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _CircadianMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTheme.bodySmall.copyWith(fontSize: 9.5, color: AppTheme.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _SleepSlider extends StatelessWidget {
  final double hours;
  final ValueChanged<double> onChanged;

  const _SleepSlider({required this.hours, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Map 6-10 to 0-1 for visual tick positions
    const min = 6.0;
    const max = 10.0;
    final markers = [6.0, 7.0, 7.5, 8.0, 9.0, 10.0];

    return Column(
      children: [
        // Value display
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${hours.toStringAsFixed(1)} hrs',
                style: AppTheme.metricValue.copyWith(
                  fontSize: 32,
                  foreground: Paint()
                    ..shader = AppTheme.primaryGradient
                        .createShader(const Rect.fromLTWH(0, 0, 120, 40)),
                )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _hoursColor(hours).withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                border: Border.all(color: _hoursColor(hours).withOpacity(0.4)),
              ),
              child: Text(
                _hoursLabel(hours),
                style: AppTheme.bodySmall.copyWith(
                  color: _hoursColor(hours),
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.royalBlue,
            inactiveTrackColor: context.surface,
            thumbColor: AppTheme.brightCyan,
            overlayColor: AppTheme.royalBlue.withOpacity(0.15),
            trackHeight: 7,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
          ),
          child: Slider(
            value: hours,
            min: min,
            max: max,
            divisions: 8,
            onChanged: onChanged,
          ),
        ),
        // Tick labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['6h', '7h', '8h', '9h', '10h']
                .map((t) => Text(t,
                    style: AppTheme.bodySmall.copyWith(
                        fontSize: 9.5, color: AppTheme.textMuted)))
                .toList(),
          ),
        ),
      ],
    );
  }

  Color _hoursColor(double h) {
    if (h >= 8.0) return AppTheme.success;
    if (h >= 7.0) return AppTheme.brightCyan;
    return AppTheme.warning;
  }

  String _hoursLabel(double h) {
    if (h >= 9.0) return 'Optimal';
    if (h >= 8.0) return 'Recommended';
    if (h >= 7.0) return 'Moderate';
    return 'Low';
  }
}

class _BedtimePicker extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _BedtimePicker({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  String _format(String t) {
    final parts = t.split(':');
    final h = int.parse(parts[0]);
    final displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    final period = (h >= 12) ? 'PM' : 'AM';
    return '${displayH.toString().padLeft(2, '0')}:${parts[1]} $period';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((t) {
        final isSelected = t == selected;
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onSelect(t);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected ? AppTheme.primaryGradient : null,
              color: isSelected ? null : context.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : context.border,
              ),
              boxShadow: isSelected
                  ? AppTheme.glowShadow(AppTheme.royalBlue, blur: 14)
                  : [],
            ),
            child: Text(
              _format(t),
              style: AppTheme.bodyMedium.copyWith(
                color: isSelected ? Colors.white : context.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AmbientBlob extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _AmbientBlob({required this.color, required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(opacity),
            blurRadius: size * 0.7,
            spreadRadius: size * 0.2,
          ),
        ],
      ),
    );
  }
}

// ─── DATA CLASSES ─────────────────────────────────────────────────────────────

class _GoalOption {
  final String id;
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;

  const _GoalOption({
    required this.id,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
  });
}

class _Module {
  final String id;
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;

  const _Module({
    required this.id,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
  });
}
