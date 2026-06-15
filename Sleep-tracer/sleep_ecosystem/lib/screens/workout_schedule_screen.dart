import 'dart:math' as math;
import 'dart:math' show pi, sin, max, min;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/workout_provider.dart';
import '../widgets/glass_card.dart';

/// Advanced Workout Calendar Screen with HRV integration, neon spline chart,
/// HUD pulsing muscle scanner, dual-ring recovery gauge, and detailed timeline.
class WorkoutScheduleScreen extends StatefulWidget {
  const WorkoutScheduleScreen({super.key});

  @override
  State<WorkoutScheduleScreen> createState() => _WorkoutScheduleScreenState();
}

class _WorkoutScheduleScreenState extends State<WorkoutScheduleScreen>
    with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────
  int _selectedIndex = 2; // Wednesday default
  bool _dedicatedRestDays = false;
  bool _showVolumeChart = true;

  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnim;
  late Animation<double> _fadeAnim;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<int> _dates = [13, 14, 15, 16, 17, 18, 19];

  // Per-day HRV insight text
  final Map<String, String> _dayInsight = {
    'Mon': 'Peak HRV window 6–9 AM. Ideal for heavy compound lifts.',
    'Tue': 'HRV dip detected. HIIT cleared but monitor fatigue.',
    'Wed': 'Recovery-grade HRV. Lower body work well tolerated.',
    'Thu': 'HRV rebounding. Steady-state aerobic recommended.',
    'Fri': 'Full-power window. Max effort compound session optimal.',
    'Sat': 'Low HRV — prioritise active recovery or full rest.',
    'Sun': 'HRV normalising. Yoga & mobility safe.',
  };

  final Map<String, Color> _dayRecoveryColor = {
    'Mon': AppTheme.success,
    'Tue': AppTheme.amber,
    'Wed': AppTheme.success,
    'Thu': AppTheme.brightCyan,
    'Fri': AppTheme.success,
    'Sat': AppTheme.danger,
    'Sun': AppTheme.brightCyan,
  };

  // Muscle groups targeted per day (for heatmap)
  final Map<String, List<String>> _muscleGroups = {
    'Mon': ['Chest', 'Shoulders', 'Triceps', 'Core'],
    'Tue': ['Full Body', 'Glutes', 'Core'],
    'Wed': ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
    'Thu': ['Cardiovascular', 'Legs'],
    'Fri': ['Chest', 'Back', 'Legs', 'Core'],
    'Sat': [],
    'Sun': ['Full Body', 'Flexibility'],
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  String get _selectedDay => _days[_selectedIndex];

  void _changeDay(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
    _fadeController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final workoutProv = context.watch<WorkoutProvider>();
    final recovery = workoutProv.recoveryScore;
    final sessions = workoutProv.schedule[_selectedDay] ?? [];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: Navigator.canPop(context),
        iconTheme: IconThemeData(color: context.textPrimary),
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Workout Calendar',
                    style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                        fontFamily: 'Times New Roman')),
                Text('Week of Jun 13–19',
                    style: AppTheme.bodySmall.copyWith(
                        color: context.textMuted,
                        fontFamily: 'Times New Roman')),
              ],
            ),
            const Spacer(),
            // Volume / Muscle Toggle
            GestureDetector(
              onTap: () => setState(() => _showVolumeChart = !_showVolumeChart),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.royalBlue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(color: AppTheme.royalBlue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                        _showVolumeChart
                            ? Icons.show_chart_rounded
                            : Icons.accessibility_new_rounded,
                        size: 14,
                        color: AppTheme.brightCyan),
                    const SizedBox(width: 6),
                    Text(
                        _showVolumeChart ? 'Trend' : 'Scanner',
                        style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.brightCyan,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            fontFamily: 'Times New Roman')),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _showAddWorkoutSheet(context, workoutProv),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 10),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── GLASSMORPHIC CALENDAR STRIP ─────────────────────
                _buildWeekCalendar(workoutProv),
                const SizedBox(height: 16),

                // ── STATS ROW ────────────────────────────────────────
                _buildStatsRow(recovery),
                const SizedBox(height: 16),

                // ── HRV INSIGHT CARD ─────────────────────────────────
                _buildHrvInsightCard(),
                const SizedBox(height: 20),

                // ── VOLUME SPLINE or HUD MUSCLE SCANNER ──────────────
                _showVolumeChart
                    ? _buildWeeklyVolumeChart(workoutProv)
                    : _buildMuscleHeatmap(),
                const SizedBox(height: 20),

                // ── TIMELINE SCHEDULE ────────────────────────────────
                Row(
                  children: [
                    Text('TIMELINE SCHEDULE',
                        style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                    const Spacer(),
                    Text('$_selectedDay',
                        style: AppTheme.labelBold.copyWith(
                            color: AppTheme.brightCyan, fontFamily: 'Times New Roman')),
                  ],
                ),
                const SizedBox(height: 12),

                if (_dedicatedRestDays || sessions.isEmpty)
                  _buildRestDayCard()
                else
                  _buildTimeline(sessions, workoutProv),

                const SizedBox(height: 20),

                // ── DUAL METRIC RECOVERY CARD ────────────────────────
                _buildRecoveryRingCard(recovery),
                const SizedBox(height: 14),

                // ── DEDICATED REST DAYS TOGGLE ───────────────────────
                _buildRestDayToggle(),
                const SizedBox(height: 24),

                // ── SAVE SCHEDULE BUTTON ─────────────────────────────
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── WEEK CALENDAR ────────────────────────────────────────────────────
  Widget _buildWeekCalendar(WorkoutProvider prov) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (i) {
          final day = _days[i];
          final date = _dates[i];
          final isSelected = _selectedIndex == i;
          final hasSessions = (prov.schedule[day] ?? []).isNotEmpty;
          final dayColor = _dayRecoveryColor[day] ?? AppTheme.textMuted;

          return GestureDetector(
            onTap: () => _changeDay(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.royalBlue.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.brightCyan.withOpacity(0.3) : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    day[0],
                    style: AppTheme.bodySmall.copyWith(
                      color: isSelected ? AppTheme.brightCyan : context.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      boxShadow: isSelected
                          ? AppTheme.glowShadow(AppTheme.royalBlue, blur: 8)
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        '$date',
                        style: TextStyle(
                          fontFamily: 'Times New Roman',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : context.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Recovery status bar indicator
                  Container(
                    width: 14,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(1.5),
                      color: hasSessions ? dayColor : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── STATS ROW ─────────────────────────────────────────────────────────
  Widget _buildStatsRow(int recovery) {
    final prov = context.read<WorkoutProvider>();
    final sessions = prov.schedule[_selectedDay] ?? [];
    final completed = sessions.where((s) => s.isCompleted).length;
    final totalDuration = sessions.fold<int>(0, (sum, s) => sum + s.duration);

    return Row(
      children: [
        _statChip(Icons.check_circle_outline_rounded, '$completed/${sessions.length}',
            'Done', AppTheme.success),
        const SizedBox(width: 8),
        _statChip(Icons.fitness_center_rounded, '${totalDuration}m', 'Volume', AppTheme.royalBlue),
        const SizedBox(width: 8),
        _statChip(Icons.favorite_border_rounded, '$recovery%', 'Recovery', AppTheme.pink),
        const SizedBox(width: 8),
        _statChip(Icons.local_fire_department_rounded, '${prov.dailyExpenditure[_selectedDay] ?? 0}',
            'kcal', AppTheme.amber),
      ],
    );
  }

  Widget _statChip(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(height: 4),
            Text(value,
                style: AppTheme.bodySmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: 'Times New Roman')),
            Text(label, style: AppTheme.bodySmall.copyWith(fontSize: 9, fontFamily: 'Times New Roman')),
          ],
        ),
      ),
    );
  }

  // ── HRV INSIGHT CARD ─────────────────────────────────────────────────
  Widget _buildHrvInsightCard() {
    final color = _dayRecoveryColor[_selectedDay] ?? AppTheme.success;
    final insight = _dayInsight[_selectedDay] ?? '';
    final hrvScore = {'Mon': 68, 'Tue': 54, 'Wed': 72, 'Thu': 63, 'Fri': 75, 'Sat': 41, 'Sun': 61};
    final hrv = hrvScore[_selectedDay] ?? 60;

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.06),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: color.withOpacity(0.35)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.04 * _pulseAnim.value),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.monitor_heart_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('HRV TELEMETRY • $_selectedDay',
                            style: AppTheme.labelBold.copyWith(color: color, fontSize: 9, fontFamily: 'Times New Roman')),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text('$hrv ms',
                              style: AppTheme.bodySmall.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  fontFamily: 'Times New Roman')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(insight,
                        style: AppTheme.bodyMedium.copyWith(
                            color: context.textPrimary,
                            fontSize: 12,
                            fontFamily: 'Times New Roman')),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── NEON SPLINE CHART FOR CALORIE TRAJECTORY ─────────────────────────
  Widget _buildWeeklyVolumeChart(WorkoutProvider prov) {
    final List<double> dailyValues = _days.map((d) => (prov.dailyExpenditure[d] ?? 0).toDouble()).toList();
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WEEKLY EXPENDITURE TRAJECTORY',
                      style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                  const SizedBox(height: 2),
                  Text('Calorie burn distribution curve',
                      style: AppTheme.bodySmall.copyWith(color: context.textMuted, fontFamily: 'Times New Roman')),
                ],
              ),
              const Spacer(),
              Text('${prov.totalWeeklyCalories} kcal',
                  style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.brightCyan,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Times New Roman')),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 100,
            width: double.infinity,
            child: CustomPaint(
              painter: NeonSplineChartPainter(
                values: dailyValues,
                selectedIndex: _selectedIndex,
                neonColor: AppTheme.royalBlue,
                gridColor: context.border,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final isSelected = i == _selectedIndex;
              return Expanded(
                child: Text(
                  _days[i][0],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Times New Roman',
                    fontSize: 9,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppTheme.brightCyan : context.textMuted,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── HUD PULSING MUSCLE HEATMAP SCANNER ──────────────────────────────
  Widget _buildMuscleHeatmap() {
    final muscles = _muscleGroups[_selectedDay] ?? [];
    final allMuscles = [
      'Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps',
      'Core', 'Quads', 'Hamstrings', 'Glutes', 'Calves',
      'Full Body', 'Cardiovascular', 'Flexibility'
    ];
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('BIOMETRIC SCANNER (HUD)', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
          const SizedBox(height: 2),
          Text('Anatomical muscle engagement mapping',
              style: AppTheme.bodySmall.copyWith(color: context.textMuted, fontFamily: 'Times New Roman')),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left side: High-Tech Custom Paint Silhouette
              Container(
                width: 110,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFF070B19).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.royalBlue.withOpacity(0.3), width: 1.2),
                ),
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _BodyHeatmapPainter(
                        activeMuscles: muscles,
                        pulseValue: _pulseAnim.value,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Right side: Active groups list
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TARGET GROUPS',
                      style: AppTheme.labelBold.copyWith(
                          fontSize: 9,
                          color: AppTheme.brightCyan,
                          fontFamily: 'Times New Roman'),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: allMuscles.map((m) {
                        final active = muscles.contains(m);
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.royalBlue.withOpacity(0.18)
                                : context.surfaceElevated.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                            border: Border.all(
                              color: active
                                  ? AppTheme.brightCyan.withOpacity(0.6)
                                  : context.border.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            m,
                            style: AppTheme.bodySmall.copyWith(
                              color: active ? Colors.white : context.textMuted,
                              fontWeight: active ? FontWeight.bold : FontWeight.normal,
                              fontSize: 10,
                              fontFamily: 'Times New Roman',
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── FUTURISTIC TIMELINE SCHEDULE ─────────────────────────────────────
  Widget _buildTimeline(List<ScheduledWorkout> sessions, WorkoutProvider prov) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sessions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = sessions[index];
        final isLast = index == sessions.length - 1;
        final intensityColor = _intensityColor(item.intensity);
        
        return GestureDetector(
          onTap: () => _showWorkoutDetailSheet(context, item, prov),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left time block
              SizedBox(
                width: 52,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    item.time,
                    style: AppTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        fontFamily: 'Times New Roman',
                        color: context.textMuted),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Dot line vertical layout
              Column(
                children: [
                  const SizedBox(height: 14),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.isCompleted ? AppTheme.success : AppTheme.royalBlue,
                      border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 2.5),
                      boxShadow: AppTheme.glowShadow(
                          item.isCompleted ? AppTheme.success : AppTheme.royalBlue,
                          blur: 6),
                    ),
                  ),
                  if (!isLast)
                    Container(width: 1.5, height: 60, color: context.border),
                ],
              ),
              const SizedBox(width: 12),

              // Futuristic workout card
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 2),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.isCompleted
                        ? AppTheme.success.withOpacity(0.05)
                        : context.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isCompleted
                          ? AppTheme.success.withOpacity(0.3)
                          : context.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (item.isCompleted
                                  ? AppTheme.success
                                  : intensityColor)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _activityIcon(item.activity),
                          color: item.isCompleted
                              ? AppTheme.success
                              : intensityColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.activity,
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Times New Roman',
                                color: item.isCompleted
                                    ? context.textMuted
                                    : context.textPrimary,
                                decoration: item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _pill('${item.duration}m', AppTheme.royalBlue),
                                const SizedBox(width: 5),
                                _pill(item.intensity, intensityColor),
                                const SizedBox(width: 5),
                                _pill('~${_calculateCalories(item.activity, item.duration, item.intensity)} kcal', AppTheme.amber),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Check icon or Start button
                      if (item.isCompleted)
                        const Icon(Icons.check_circle_rounded,
                            color: AppTheme.success, size: 22)
                      else
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            prov.toggleWorkoutCompletion(_selectedDay, item.id);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                            ),
                            child: const Text('Start',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Times New Roman')),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(text,
          style: AppTheme.bodySmall.copyWith(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              fontFamily: 'Times New Roman')),
    );
  }

  Widget _buildRestDayCard() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                scale: _pulseAnim.value,
                child: child,
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.amber.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.spa_rounded, color: AppTheme.amber, size: 36),
              ),
            ),
            const SizedBox(height: 14),
            Text('Rest & Rebuild Day',
                style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.bold, color: AppTheme.amber, fontFamily: 'Times New Roman')),
            const SizedBox(height: 4),
            Text('Autonomic recovery prioritised — sleep quality will improve.',
                style: AppTheme.bodySmall.copyWith(color: context.textMuted, fontFamily: 'Times New Roman'),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ── DUAL CONCENTRIC NEON RECOVERY METER ──────────────────────────────
  Widget _buildRecoveryRingCard(int recovery) {
    final color = recovery >= 75
        ? AppTheme.success
        : recovery >= 50
            ? AppTheme.amber
            : AppTheme.danger;
    final label = recovery >= 75
        ? 'Excellent — Peak performance window'
        : recovery >= 50
            ? 'Good — Moderate intensity recommended'
            : 'Low — Prioritise recovery today';

    return GlassCard(
      glowColor: color,
      child: Row(
        children: [
          // Concentric Dual Ring painter
          SizedBox(
            width: 72,
            height: 72,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _RecoveryRingPainter(
                    progress: recovery / 100,
                    color: color,
                    trackColor: context.border,
                    pulse: _pulseAnim.value,
                  ),
                  child: Center(
                    child: Text('$recovery%',
                        style: AppTheme.bodySmall.copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            fontFamily: 'Times New Roman')),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AUTONOMIC RECOVERY STATUS',
                    style: AppTheme.labelBold.copyWith(color: color, fontSize: 9, fontFamily: 'Times New Roman')),
                const SizedBox(height: 4),
                Text(label,
                    style: AppTheme.bodyMedium.copyWith(
                        color: context.textPrimary,
                        fontSize: 12,
                        fontFamily: 'Times New Roman')),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  child: LinearProgressIndicator(
                    value: recovery / 100,
                    backgroundColor: context.border,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── REST TOGGLE ────────────────────────────────────────────────────────
  Widget _buildRestDayToggle() {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppTheme.amber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.hotel_rounded,
                color: _dedicatedRestDays
                    ? AppTheme.amber
                    : context.textMuted,
                size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dedicated Recovery Days',
                    style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Times New Roman',
                        color: context.textPrimary)),
                const SizedBox(height: 2),
                Text('Skip training to optimise sleep cycles',
                    style: AppTheme.bodySmall.copyWith(color: context.textMuted, fontFamily: 'Times New Roman')),
              ],
            ),
          ),
          Switch(
            value: _dedicatedRestDays,
            activeColor: AppTheme.amber,
            activeTrackColor: AppTheme.amber.withOpacity(0.3),
            inactiveTrackColor: context.border,
            onChanged: (v) {
              HapticFeedback.lightImpact();
              setState(() => _dedicatedRestDays = v);
            },
          ),
        ],
      ),
    );
  }

  // ── SAVE BUTTON ────────────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 18),
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(children: [
                  Icon(Icons.check_circle_rounded, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Schedule synced to your wearable ✅', style: TextStyle(fontFamily: 'Times New Roman')),
                ]),
                backgroundColor: AppTheme.success,
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
          ),
          icon: const Icon(Icons.save_rounded, color: Colors.white, size: 18),
          label: const Text('Save & Sync Schedule',
              style: TextStyle(
                  fontFamily: 'Times New Roman',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ),
    );
  }

  // ── WORKOUT DETAIL BOTTOM SHEET ───────────────────────────────────────
  void _showWorkoutDetailSheet(
      BuildContext context, ScheduledWorkout item, WorkoutProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusMd)),
          border: Border.all(color: context.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: context.border,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _intensityColor(item.intensity).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Icon(_activityIcon(item.activity),
                      color: _intensityColor(item.intensity), size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.activity,
                          style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Times New Roman',
                              color: context.textPrimary)),
                      Text('$_selectedDay · ${item.time}',
                          style: AppTheme.bodySmall
                              .copyWith(color: context.textMuted, fontFamily: 'Times New Roman')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Detail stats grid
            Row(
              children: [
                _detailStat('Duration', '${item.duration} min',
                    Icons.timer_rounded, AppTheme.royalBlue),
                _detailStat('Intensity', item.intensity,
                    Icons.speed_rounded, _intensityColor(item.intensity)),
                _detailStat('Est. Burn', '${_calculateCalories(item.activity, item.duration, item.intensity)} kcal',
                    Icons.local_fire_department_rounded, AppTheme.amber),
                _detailStat('Heart Rate', '${_intensityHR(item.intensity)} bpm',
                    Icons.favorite_rounded, AppTheme.pink),
              ],
            ),
            const SizedBox(height: 20),
            // Intensity bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Effort Intensity',
                        style: AppTheme.bodySmall.copyWith(color: context.textMuted, fontFamily: 'Times New Roman')),
                    Text(item.intensity,
                        style: AppTheme.bodySmall.copyWith(
                            color: _intensityColor(item.intensity),
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Times New Roman')),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  child: LinearProgressIndicator(
                    value: _intensityFraction(item.intensity),
                    backgroundColor: context.border,
                    valueColor: AlwaysStoppedAnimation(
                        _intensityColor(item.intensity)),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(
                        item.isCompleted
                            ? Icons.remove_circle_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 16),
                    label: Text(item.isCompleted ? 'Mark Incomplete' : 'Mark Done', style: const TextStyle(fontFamily: 'Times New Roman')),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: context.border),
                      foregroundColor: context.textPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusFull)),
                    ),
                    onPressed: () {
                      prov.toggleWorkoutCompletion(_selectedDay, item.id);
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 16),
                      label: const Text('Start Now',
                          style: TextStyle(color: Colors.white, fontFamily: 'Times New Roman')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusFull)),
                      ),
                      onPressed: () => Navigator.pop(context),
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

  Widget _detailStat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 4),
          Text(value,
              style: AppTheme.bodySmall.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Times New Roman',
                  fontSize: 11)),
          Text(label, style: AppTheme.bodySmall.copyWith(fontSize: 9, fontFamily: 'Times New Roman')),
        ],
      ),
    );
  }

  // ── ADD WORKOUT SHEET ─────────────────────────────────────────────────
  void _showAddWorkoutSheet(BuildContext context, WorkoutProvider prov) {
    String selectedType = 'Strength';
    String selectedIntensity = 'Moderate';
    int duration = 45;
    final types = ['Strength', 'Cardio', 'HIIT', 'Yoga', 'Cycling', 'Mobility'];
    final intensities = ['Low', 'Moderate', 'High', 'Peak'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radiusMd)),
              border: Border.all(color: context.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                        color: context.border,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Add Workout — $_selectedDay',
                    style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                        color: context.textPrimary)),
                const SizedBox(height: 16),

                Text('WORKOUT TYPE', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: types.map((t) {
                    final sel = t == selectedType;
                    return GestureDetector(
                      onTap: () => setSheet(() => selectedType = t),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.royalBlue.withOpacity(0.2)
                              : context.surfaceElevated.withOpacity(0.4),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusFull),
                          border: Border.all(
                              color: sel
                                  ? AppTheme.royalBlue
                                  : context.border),
                        ),
                        child: Text(t,
                            style: AppTheme.bodySmall.copyWith(
                                color: sel
                                    ? AppTheme.royalBlue
                                    : context.textMuted,
                                fontFamily: 'Times New Roman',
                                fontWeight: FontWeight.w600)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text('INTENSITY', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                const SizedBox(height: 8),
                Row(
                  children: intensities.map((intensity) {
                    final sel = intensity == selectedIntensity;
                    final c = _intensityColor(intensity);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setSheet(() => selectedIntensity = intensity),
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? c.withOpacity(0.15) : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(
                                color: sel ? c : context.border),
                          ),
                          child: Column(
                            children: [
                              Container(
                                  width: 8, height: 8,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: sel ? c : context.border)),
                              const SizedBox(height: 4),
                              Text(intensity,
                                  style: AppTheme.bodySmall.copyWith(
                                      color: sel ? c : context.textMuted,
                                      fontSize: 9,
                                      fontFamily: 'Times New Roman',
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Text('DURATION', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                    const Spacer(),
                    Text('$duration min',
                        style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.royalBlue,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Times New Roman')),
                  ],
                ),
                Slider(
                  value: duration.toDouble(),
                  min: 10,
                  max: 120,
                  divisions: 22,
                  activeColor: AppTheme.royalBlue,
                  inactiveColor: context.border,
                  onChanged: (v) => setSheet(() => duration = v.round()),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                      boxShadow:
                          AppTheme.glowShadow(AppTheme.royalBlue, blur: 12),
                    ),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 18),
                      label: const Text('Add to Schedule',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusFull)),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        prov.logWorkout(selectedType, duration);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '$selectedType added to $_selectedDay! 💪', style: const TextStyle(fontFamily: 'Times New Roman')),
                            backgroundColor: AppTheme.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd)),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HELPERS ────────────────────────────────────────────────────────────
  int _calculateCalories(String activity, int duration, String intensity) {
    double met = 8.0; // Default: Moderate cardio/strength
    final act = activity.toLowerCase();
    
    if (act.contains('run') || act.contains('cardio') || act.contains('hiit')) {
      met = 10.0;
    } else if (act.contains('cycl') || act.contains('bike') || act.contains('swim')) {
      met = 7.5;
    } else if (act.contains('yoga') || act.contains('stretch') || act.contains('mobility') || act.contains('flexibility')) {
      met = 2.5;
    } else if (act.contains('strength') || act.contains('lift') || act.contains('hypertrophy') || act.contains('body')) {
      met = 6.0;
    }

    // Adjust by intensity level
    double intensityFactor = 1.0;
    switch (intensity.toLowerCase()) {
      case 'low':
        intensityFactor = 0.6;
        break;
      case 'moderate':
      case 'zone 2':
        intensityFactor = 1.0;
        break;
      case 'high':
        intensityFactor = 1.3;
        break;
      case 'peak':
        intensityFactor = 1.6;
        break;
    }

    // Assumptions: average weight of 75kg
    return (met * intensityFactor * 1.31 * duration).round();
  }

  Color _intensityColor(String intensity) {
    switch (intensity.toLowerCase()) {
      case 'low': return AppTheme.brightCyan;
      case 'moderate': return AppTheme.success;
      case 'zone 2': return AppTheme.success;
      case 'high': return AppTheme.amber;
      case 'peak': return AppTheme.danger;
      default: return AppTheme.royalBlue;
    }
  }

  double _intensityFraction(String intensity) {
    switch (intensity.toLowerCase()) {
      case 'low': return 0.25;
      case 'zone 2': return 0.35;
      case 'moderate': return 0.5;
      case 'high': return 0.75;
      case 'peak': return 1.0;
      default: return 0.5;
    }
  }

  int _intensityHR(String intensity) {
    switch (intensity.toLowerCase()) {
      case 'low': return 95;
      case 'zone 2': return 128;
      case 'moderate': return 138;
      case 'high': return 155;
      case 'peak': return 172;
      default: return 135;
    }
  }

  IconData _activityIcon(String activity) {
    final l = activity.toLowerCase();
    if (l.contains('run') || l.contains('cardio')) return Icons.directions_run_rounded;
    if (l.contains('cycl') || l.contains('bike')) return Icons.directions_bike_rounded;
    if (l.contains('yoga') || l.contains('stretch') || l.contains('mobility')) {
      return Icons.self_improvement_rounded;
    }
    if (l.contains('hiit')) return Icons.bolt_rounded;
    return Icons.fitness_center_rounded;
  }
}

// ── RECOVERY DUAL RING PAINTER ───────────────────────────────────────────
class _RecoveryRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double pulse;

  _RecoveryRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    
    // Primary outer ring (Recovery Score)
    final outerRadius = min(cx, cy) - 4;
    const strokeW = 6.0;
    const startAngle = -pi / 2;

    // Track Outer
    canvas.drawCircle(
      Offset(cx, cy),
      outerRadius,
      Paint()
        ..color = trackColor.withOpacity(0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // Progress Outer Arc
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: outerRadius),
      startAngle,
      2 * pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    // Inner Secondary Ring (Clinically representing target sleep alignment consistency)
    final innerRadius = outerRadius - 10;
    const innerStrokeW = 3.5;

    // Track Inner
    canvas.drawCircle(
      Offset(cx, cy),
      innerRadius,
      Paint()
        ..color = trackColor.withOpacity(0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = innerStrokeW,
    );

    // Progress Inner Arc (simulated target consistency, 88%)
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: innerRadius),
      startAngle,
      2 * pi * (progress * 1.1).clamp(0.0, 1.0),
      false,
      Paint()
        ..color = AppTheme.brightCyan.withOpacity(0.6 + 0.4 * (1.0 - pulse))
        ..style = PaintingStyle.stroke
        ..strokeWidth = innerStrokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RecoveryRingPainter old) =>
      old.progress != progress || old.color != color || old.pulse != pulse;
}

// ── NEON SPLINE CHART PAINTER ────────────────────────────────────────────
class NeonSplineChartPainter extends CustomPainter {
  final List<double> values;
  final int selectedIndex;
  final Color neonColor;
  final Color gridColor;

  NeonSplineChartPainter({
    required this.values,
    required this.selectedIndex,
    required this.neonColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    if (values.isEmpty) return;

    final double maxVal = values.reduce(max);
    final double minVal = 0.0;
    final double range = maxVal - minVal == 0 ? 1.0 : maxVal - minVal;

    final int count = values.length;
    final double stepX = width / (count - 1);

    // Draw horizontal grid lines
    final gridPaint = Paint()
      ..color = gridColor.withOpacity(0.1)
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final double y = height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
    }

    final List<Offset> points = [];
    for (int i = 0; i < count; i++) {
      final double x = i * stepX;
      // Map value to coordinate
      final double y = height - ((values[i] - minVal) / range) * (height * 0.7) - 10;
      points.add(Offset(x, y));
    }

    // Path for spline
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final controlPoint1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      final controlPoint2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
      path.cubicTo(
        controlPoint1.dx, controlPoint1.dy,
        controlPoint2.dx, controlPoint2.dy,
        p2.dx, p2.dy,
      );
    }

    // Fill path underneath
    final fillPath = Path.from(path);
    fillPath.lineTo(points.last.dx, height);
    fillPath.lineTo(points.first.dx, height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [neonColor.withOpacity(0.2), neonColor.withOpacity(0.0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, width, height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    // Glow under line
    final glowPaint = Paint()
      ..color = neonColor.withOpacity(0.25)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, glowPaint);

    // Main line stroke
    final linePaint = Paint()
      ..color = neonColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    // Draw active indicator dots
    for (int i = 0; i < points.length; i++) {
      final isSelected = i == selectedIndex;
      final pointPaint = Paint()
        ..color = isSelected ? Colors.white : neonColor
        ..style = PaintingStyle.fill;

      if (isSelected) {
        final outerGlow = Paint()
          ..color = neonColor.withOpacity(0.4)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(points[i], 8, outerGlow);
      }

      canvas.drawCircle(points[i], isSelected ? 4.5 : 3.0, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant NeonSplineChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex || oldDelegate.values != values;
  }
}

// ── HUD BIOMETRIC HEATMAP PAINTER ────────────────────────────────────────
class _BodyHeatmapPainter extends CustomPainter {
  final List<String> activeMuscles;
  final double pulseValue;

  _BodyHeatmapPainter({
    required this.activeMuscles,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // Draw HUD Grid Lines inside scanner box
    final hudPaint = Paint()
      ..color = AppTheme.royalBlue.withOpacity(0.08)
      ..strokeWidth = 0.8;
    
    // Draw 4 vertical gridlines
    for (int i = 1; i <= 4; i++) {
      final double x = width * i / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, height), hudPaint);
    }
    // Draw 6 horizontal gridlines
    for (int i = 1; i <= 6; i++) {
      final double y = height * i / 7;
      canvas.drawLine(Offset(0, y), Offset(width, y), hudPaint);
    }

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Coordinate centers
    final cx = width / 2;
    final cy = height / 2 + 10; // offset slightly down
    
    // 1. Head
    final headRect = Rect.fromCenter(center: Offset(cx, cy - 68), width: 18, height: 18);
    _drawSegment(canvas, headRect, paint, activeMuscles.contains('Full Body') || activeMuscles.contains('Flexibility'), AppTheme.brightCyan, glowPaint);
    
    // 2. Shoulders
    final shoulderPath = Path()
      ..moveTo(cx - 28, cy - 48)
      ..lineTo(cx + 28, cy - 48)
      ..lineTo(cx + 24, cy - 38)
      ..lineTo(cx - 24, cy - 38)
      ..close();
    _drawPathSegment(canvas, shoulderPath, paint, activeMuscles.contains('Shoulders') || activeMuscles.contains('Full Body'), AppTheme.purple, glowPaint);

    // 3. Torso / Chest / Back
    final chestRect = Rect.fromLTWH(cx - 21, cy - 36, 42, 20);
    _drawSegment(canvas, chestRect, paint, activeMuscles.contains('Chest') || activeMuscles.contains('Back') || activeMuscles.contains('Full Body') || activeMuscles.contains('Cardiovascular'), AppTheme.royalBlue, glowPaint);

    // 4. Core / Abs
    final coreRect = Rect.fromLTWH(cx - 15, cy - 14, 30, 20);
    _drawSegment(canvas, coreRect, paint, activeMuscles.contains('Core') || activeMuscles.contains('Full Body'), AppTheme.amber, glowPaint);

    // 5. Arms (Left / Right)
    final leftArm = Rect.fromLTWH(cx - 35, cy - 36, 11, 38);
    final rightArm = Rect.fromLTWH(cx + 24, cy - 36, 11, 38);
    _drawSegment(canvas, leftArm, paint, activeMuscles.contains('Biceps') || activeMuscles.contains('Triceps') || activeMuscles.contains('Full Body'), AppTheme.brightCyan, glowPaint);
    _drawSegment(canvas, rightArm, paint, activeMuscles.contains('Biceps') || activeMuscles.contains('Triceps') || activeMuscles.contains('Full Body'), AppTheme.brightCyan, glowPaint);

    // 6. Glutes / Hips
    final glutesRect = Rect.fromLTWH(cx - 19, cy + 8, 38, 12);
    _drawSegment(canvas, glutesRect, paint, activeMuscles.contains('Glutes') || activeMuscles.contains('Full Body'), AppTheme.pink, glowPaint);

    // 7. Quads / Upper Legs
    final leftQuad = Rect.fromLTWH(cx - 17, cy + 22, 14, 40);
    final rightQuad = Rect.fromLTWH(cx + 3, cy + 22, 14, 40);
    _drawSegment(canvas, leftQuad, paint, activeMuscles.contains('Quads') || activeMuscles.contains('Hamstrings') || activeMuscles.contains('Full Body'), AppTheme.royalBlue, glowPaint);
    _drawSegment(canvas, rightQuad, paint, activeMuscles.contains('Quads') || activeMuscles.contains('Hamstrings') || activeMuscles.contains('Full Body'), AppTheme.royalBlue, glowPaint);

    // 8. Calves / Lower Legs
    final leftCalf = Rect.fromLTWH(cx - 15, cy + 66, 10, 36);
    final rightCalf = Rect.fromLTWH(cx + 5, cy + 66, 10, 36);
    _drawSegment(canvas, leftCalf, paint, activeMuscles.contains('Calves') || activeMuscles.contains('Full Body'), AppTheme.brightCyan, glowPaint);
    _drawSegment(canvas, rightCalf, paint, activeMuscles.contains('Calves') || activeMuscles.contains('Full Body'), AppTheme.brightCyan, glowPaint);

    // Scanning horizontal sweep bar visual
    final sweepY = (height * 0.9) * ((math.sin(pulseValue * math.pi * 2) + 1.0) / 2.0) + (height * 0.05);
    final sweepPaint = Paint()
      ..color = AppTheme.brightCyan.withOpacity(0.3)
      ..strokeWidth = 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawLine(Offset(0, sweepY), Offset(width, sweepY), sweepPaint);
  }

  void _drawSegment(Canvas canvas, Rect rect, Paint basePaint, bool isActive, Color activeColor, Paint glowPaint) {
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
    if (isActive) {
      // Apply pulsing opacity based on pulseValue
      final double intensity = 0.5 + 0.5 * pulseValue;
      glowPaint.color = activeColor.withOpacity(0.3 * intensity);
      canvas.drawRRect(rRect, glowPaint);
      
      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [activeColor, activeColor.withOpacity(0.6)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(rRect, fillPaint);

      // Stroke outline
      final strokePaint = Paint()
        ..color = activeColor.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawRRect(rRect, strokePaint);
    } else {
      canvas.drawRRect(rRect, basePaint);
    }
  }

  void _drawPathSegment(Canvas canvas, Path path, Paint basePaint, bool isActive, Color activeColor, Paint glowPaint) {
    if (isActive) {
      final double intensity = 0.5 + 0.5 * pulseValue;
      glowPaint.color = activeColor.withOpacity(0.3 * intensity);
      canvas.drawPath(path, glowPaint);
      
      final fillPaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      // Stroke outline
      final strokePaint = Paint()
        ..color = activeColor.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawPath(path, strokePaint);
    } else {
      canvas.drawPath(path, basePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BodyHeatmapPainter oldDelegate) =>
      oldDelegate.activeMuscles != activeMuscles || oldDelegate.pulseValue != pulseValue;
}
