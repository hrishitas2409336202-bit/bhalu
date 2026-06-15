import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../providers/workout_provider.dart';
import '../providers/sleep_provider.dart';
import '../widgets/glass_card.dart';

/// Activity & Strain Screen — Trend Overview chart, Active Calories, Peak HR, High Strain alert, Log Workout.
class WorkoutStrainScreen extends StatefulWidget {
  const WorkoutStrainScreen({super.key});

  @override
  State<WorkoutStrainScreen> createState() => _WorkoutStrainScreenState();
}

class _WorkoutStrainScreenState extends State<WorkoutStrainScreen> {
  bool _showCalories = true; // toggle between Calories and HR view

  @override
  Widget build(BuildContext context) {
    final workoutProv = context.watch<WorkoutProvider>();
    final sleepProv = context.watch<SleepProvider>();

    final recovery = workoutProv.recoveryScore;
    final caloriesBurned = workoutProv.dailyCaloriesBurned;
    final peakHR = workoutProv.sessions.isNotEmpty
        ? workoutProv.sessions
            .where((s) => s.isCompleted)
            .fold(0, (max, s) => s.avgHeartRate > max ? s.avgHeartRate : max)
        : (sleepProv.latestHR?.maxHR ?? 0);
    final activeCalories = caloriesBurned;

    final bool highStrain = workoutProv.activeStrain > 14.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Text('Activity & Strain', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                border: Border.all(color: AppTheme.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sync_rounded, size: 12, color: AppTheme.success),
                  const SizedBox(width: 4),
                  Text(
                    'SYNC APPLE HEALTH',
                    style: AppTheme.labelBold.copyWith(color: AppTheme.success, fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: Navigator.canPop(context),
        iconTheme: IconThemeData(color: AppTheme.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── TREND OVERVIEW CARD ────────────────────────────
              GlassCard(
                glowColor: AppTheme.royalBlue,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DAILY BURN & HR INTENSITY', style: AppTheme.labelBold),
                            const SizedBox(height: 2),
                            Text('Trend Overview', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        // Toggle chips
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Row(
                            children: [
                              _ToggleChip(label: 'Calories', isActive: _showCalories, onTap: () => setState(() => _showCalories = true)),
                              _ToggleChip(label: 'HR', isActive: !_showCalories, onTap: () => setState(() => _showCalories = false)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 160,
                      child: _buildTrendChart(workoutProv, sleepProv),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── STATS ROW ───────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, color: AppTheme.brightCyan, size: 18),
                              const SizedBox(width: 6),
                              Text('ACTIVE CALORIES', style: AppTheme.labelBold.copyWith(color: AppTheme.brightCyan, fontSize: 9)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$activeCalories kcal',
                            style: AppTheme.metricValue.copyWith(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.favorite_rounded, color: AppTheme.danger, size: 18),
                              const SizedBox(width: 6),
                              Text('PEAK HR', style: AppTheme.labelBold.copyWith(color: AppTheme.danger, fontSize: 9)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$peakHR BPM',
                            style: AppTheme.metricValue.copyWith(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── RECOVERY / STRAIN DIALS ─────────────────────────
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          Text('RECOVERY', style: AppTheme.labelBold.copyWith(
                              color: recovery >= 75 ? AppTheme.success : (recovery >= 50 ? AppTheme.warning : AppTheme.danger))),
                          const SizedBox(height: 12),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: recovery / 100,
                                  strokeWidth: 7,
                                  backgroundColor: AppTheme.cardDark,
                                  valueColor: AlwaysStoppedAnimation(
                                    recovery >= 75 ? AppTheme.success : (recovery >= 50 ? AppTheme.warning : AppTheme.danger),
                                  ),
                                ),
                              ),
                              Text('$recovery%', style: AppTheme.metricValue.copyWith(fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            recovery >= 75 ? 'Optimal' : (recovery >= 50 ? 'Moderate' : 'Rest Mode'),
                            style: AppTheme.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: recovery >= 75 ? AppTheme.success : (recovery >= 50 ? AppTheme.warning : AppTheme.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          Text('DAY STRAIN', style: AppTheme.labelBold.copyWith(color: AppTheme.royalBlue)),
                          const SizedBox(height: 12),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: (workoutProv.activeStrain / 21.0).clamp(0, 1),
                                  strokeWidth: 7,
                                  backgroundColor: AppTheme.cardDark,
                                  valueColor: const AlwaysStoppedAnimation(AppTheme.royalBlue),
                                ),
                              ),
                              Text(
                                workoutProv.activeStrain.toStringAsFixed(1),
                                style: AppTheme.metricValue.copyWith(fontSize: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('/ 21.0 max', style: AppTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── HIGH STRAIN ALERT ───────────────────────────────
              if (highStrain) ...[
                GlassCard(
                  borderLeftColor: AppTheme.warning,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: AppTheme.warning, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('High Strain Detected Today',
                                style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.warning)),
                            const SizedBox(height: 4),
                            Text(
                              'Your physical activity has exceeded your normal baseline. Your optimal sleep need has increased to 9h 15m for full recovery and muscle repair.',
                              style: AppTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ] else ...[
                GlassCard(
                  borderLeftColor: AppTheme.success,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recovery Window Active',
                                style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.success)),
                            const SizedBox(height: 4),
                            Text('Your HRV levels indicate peak recovery. Strength training is highly recommended today.', style: AppTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ─── WORKOUT SESSIONS ────────────────────────────────
              if (workoutProv.sessions.isNotEmpty) ...[
                Text('ACTIVE WORKOUT SESSIONS', style: AppTheme.labelBold),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: workoutProv.sessions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final session = workoutProv.sessions[index];
                    return GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.royalBlue.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: Icon(_getWorkoutIcon(session.typeLabel), color: AppTheme.royalBlue, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(session.typeLabel, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                                Text('${session.durationMinutes} min • Avg HR: ${session.avgHeartRate} bpm', style: AppTheme.bodySmall),
                              ],
                            ),
                          ),
                          Text('+${session.caloriesBurned} kcal',
                              style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.brightCyan)),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],

              // ─── LOG WORKOUT BUTTON ──────────────────────────────
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 16),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _showLogWorkoutSheet(context, workoutProv),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
                    ),
                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                    label: const Text('Log Workout',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendChart(WorkoutProvider workoutProv, SleepProvider sleepProv) {
    final days = workoutProv.dailyExpenditure.keys.toList();

    if (days.isEmpty) {
      return _mockTrendChart();
    }

    final Map<String, double> hrData = {
      'Mon': 135.0,
      'Tue': 148.0,
      'Wed': 95.0,
      'Thu': 110.0,
      'Fri': 145.0,
      'Sat': 80.0,
      'Sun': 98.0,
    };

    final List<double> values = _showCalories
        ? workoutProv.dailyExpenditure.values.map((e) => e.toDouble()).toList()
        : days.map((day) => hrData[day] ?? 100.0).toList();

    final maxVal = values.reduce((a, b) => a > b ? a : b).clamp(50.0, 4000.0);
    final double maxYVal = _showCalories ? maxVal * 1.25 : 180.0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxYVal,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => AppTheme.cardDarkElevated.withOpacity(0.9),
            tooltipBorder: BorderSide(color: AppTheme.glassBorder),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final val = rod.toY.toInt();
              return BarTooltipItem(
                _showCalories ? '$val kcal' : '$val BPM',
                TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _showCalories ? AppTheme.brightCyan : AppTheme.danger,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(days[idx], style: AppTheme.bodySmall.copyWith(fontSize: 9)),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxYVal / 3,
          getDrawingHorizontalLine: (value) => FlLine(color: AppTheme.glassBorder, strokeWidth: 0.5),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(days.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: values[i],
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: _showCalories
                      ? [AppTheme.royalBlue, AppTheme.brightCyan]
                      : [AppTheme.danger, AppTheme.warning],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _mockTrendChart() {
    final mockCal = [560.0, 780.0, 430.0, 920.0, 650.0, 1100.0, 750.0];
    final mockHR = [110.0, 135.0, 95.0, 142.0, 115.0, 150.0, 120.0];
    final days = ['WED', 'THU', 'FRI', 'SAT', 'SUN', 'MON', 'TUE'];
    
    final List<double> values = _showCalories ? mockCal : mockHR;
    final double maxYVal = _showCalories ? 1400.0 : 180.0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxYVal,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => AppTheme.cardDarkElevated.withOpacity(0.9),
            tooltipBorder: BorderSide(color: AppTheme.glassBorder),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final val = rod.toY.toInt();
              return BarTooltipItem(
                _showCalories ? '$val kcal' : '$val BPM',
                TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _showCalories ? AppTheme.brightCyan : AppTheme.danger,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(days[idx], style: AppTheme.bodySmall.copyWith(fontSize: 8)),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxYVal / 3,
          getDrawingHorizontalLine: (value) => FlLine(color: AppTheme.glassBorder, strokeWidth: 0.5),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(values.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: values[i],
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: _showCalories
                      ? [AppTheme.royalBlue, AppTheme.brightCyan]
                      : [AppTheme.danger, AppTheme.warning],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showLogWorkoutSheet(BuildContext context, WorkoutProvider workoutProv) {
    String selectedType = 'Running';
    int duration = 30;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDarkElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLg)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Log Workout', style: AppTheme.headlineSmall),
              const SizedBox(height: 20),
              Text('Workout Type', style: AppTheme.labelBold),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Running', 'Cycling', 'Swimming', 'Strength', 'Yoga'].map((type) {
                    final isSelected = selectedType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setSheetState(() => selectedType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.royalBlue : AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                            border: Border.all(color: isSelected ? AppTheme.royalBlue : AppTheme.glassBorder),
                          ),
                          child: Text(type,
                              style: AppTheme.bodySmall.copyWith(
                                  color: isSelected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Text('Duration: $duration min', style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
              Slider(
                value: duration.toDouble(),
                min: 10,
                max: 120,
                divisions: 22,
                activeColor: AppTheme.royalBlue,
                inactiveColor: AppTheme.cardDark,
                onChanged: (v) => setSheetState(() => duration = v.round()),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    workoutProv.logWorkout(selectedType, duration);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$selectedType ($duration min) logged!'),
                        backgroundColor: AppTheme.cardDarkElevated,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Text('Save Workout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getWorkoutIcon(String type) {
    switch (type.toLowerCase()) {
      case 'running': case 'run': return Icons.directions_run_rounded;
      case 'cycling': case 'bike': return Icons.directions_bike_rounded;
      case 'swimming': case 'swim': return Icons.pool_rounded;
      case 'strength': return Icons.fitness_center_rounded;
      case 'yoga': return Icons.self_improvement_rounded;
      default: return Icons.fitness_center_rounded;
    }
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleChip({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.royalBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Text(label,
            style: AppTheme.bodySmall.copyWith(
                color: isActive ? Colors.white : AppTheme.textMuted,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}
