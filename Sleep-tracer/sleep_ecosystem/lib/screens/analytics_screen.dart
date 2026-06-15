import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../providers/sleep_provider.dart';
import '../models/sleep_data.dart';
import '../widgets/glass_card.dart';
import 'nutrition_screen.dart';
import 'package:flutter/foundation.dart';
import 'chronotype_test_screen.dart';
// ignore: avoid_web_libraries_in_flutter
import 'package:universal_html/html.dart' as html;
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';

/// Advanced Insights Screen — Sleep Cycle Analysis, stage stats, scientific insight, weekly comparison.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  String _period = 'Last Night';
  int? _selectedChartHour;
  int _activeTab = 0;

  // Advanced graph layer controls
  bool _showStagesLayer = true;
  bool _showHRLayer = false;
  bool _showSpO2Layer = false;
  bool _isClinicalMode = true;

  late AnimationController _entryController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  void _exportCSV(SleepProvider sleepProv) {
    if (kIsWeb) {
      final csv = 'Day,Hours,Efficiency,Score,Mood,Energy\n' +
          sleepProv.logs.map((l) => '${l.day},${l.hours},${l.efficiency},${l.score},${l.mood},${l.energy}').join('\n');
      final bytes = utf8.encode(csv);
      final blob = html.Blob([bytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'sleep_telemetry.csv')
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV telemetry exported to device storage (simulation)', style: TextStyle(fontFamily: 'Times New Roman')),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sleepProv = context.watch<SleepProvider>();
    final isNight = _period == 'Last Night';
    final isWeek = _period == 'Week';

    // Mock calculations/state for tabs
    const hrv = 74;
    const phase = 85;
    const consistency = 92;

    return Scaffold(
      backgroundColor: context.background,
      body: Stack(
        children: [
          // Background ambient blobs
          Positioned(
            top: -80,
            left: -80,
            child: _AmbientBlob(color: AppTheme.royalBlue, size: 300, opacity: 0.08),
          ),
          Positioned(
            bottom: 120,
            right: -60,
            child: _AmbientBlob(color: AppTheme.purple, size: 250, opacity: 0.05),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── HEADER ───
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: AppTheme.primaryGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.royalBlue.withOpacity(0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: const Icon(Icons.nightlight_round, color: Colors.white, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Sleep Analytics',
                                style: context.titleMedium.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  fontFamily: 'Times New Roman',
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: Icon(Icons.settings_outlined, size: 22, color: AppTheme.textMuted),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ─── PERIOD SWITCHER ───
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: context.surface.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          border: Border.all(color: context.border),
                        ),
                        child: Row(
                          children: ['Last Night', 'Week', 'Month'].map((p) {
                            final isSel = _period == p;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  setState(() => _period = p);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: isSel ? AppTheme.primaryGradient : null,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                    boxShadow: isSel ? AppTheme.glowShadow(AppTheme.royalBlue, blur: 8) : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      p,
                                      style: context.bodyMedium.copyWith(
                                        color: isSel ? Colors.white : context.textSecondary,
                                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                        fontSize: 12,
                                        fontFamily: 'Times New Roman',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ─── SLEEP GRAPH CARD ───
                      GlassCard(
                        glowColor: AppTheme.royalBlue,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('HYPNOGRAM STAGES', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                                    const SizedBox(height: 2),
                                    Text(
                                      _isClinicalMode ? 'Dynamic Multi-Layer Telemetry' : 'Macro Sleep Cycles',
                                      style: context.bodySmall.copyWith(fontSize: 10, fontFamily: 'Times New Roman'),
                                    ),
                                  ],
                                ),
                                if (_isClinicalMode && isNight)
                                  const Icon(Icons.analytics_rounded, color: AppTheme.brightCyan, size: 16),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Chart Legends
                            Row(
                              children: [
                                _legendLine(AppTheme.royalBlue, 'Stages', isDashed: false),
                                if (_isClinicalMode && _showHRLayer && isNight) ...[
                                  const SizedBox(width: 12),
                                  _legendLine(AppTheme.danger, 'HR', isDashed: true),
                                ],
                                if (_isClinicalMode && _showSpO2Layer && isNight) ...[
                                  const SizedBox(width: 12),
                                  _legendLine(AppTheme.brightCyan, 'SpO₂', isDashed: true),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Telemetry filter chips (Clinical Only)
                            if (_isClinicalMode && isNight) ...[
                              Row(
                                children: [
                                  _layerFilterChip('Stages', _showStagesLayer, (val) {
                                    setState(() => _showStagesLayer = val);
                                  }),
                                  const SizedBox(width: 8),
                                  _layerFilterChip('Heart Rate', _showHRLayer, (val) {
                                    setState(() => _showHRLayer = val);
                                  }),
                                  const SizedBox(width: 8),
                                  _layerFilterChip('SpO₂', _showSpO2Layer, (val) {
                                    setState(() => _showSpO2Layer = val);
                                  }),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],

                            // The main chart widget
                            SizedBox(
                              height: 200,
                              child: _buildChart(sleepProv),
                            ),
                          ],
                        ),
                      ),

                      // Tooltip/Selected Spot Details Card
                      _buildSelectedSpotDetails(),

                      // AI Sleep Insights Card (Simple View Only)
                      if (!_isClinicalMode) ...[
                        const SizedBox(height: 16),
                        _buildSimpleInsightsCard(context),
                      ],

                      // ─── CHRONOTYPE CIRCADIAN CARD ───
                      const SizedBox(height: 16),
                      GlassCard(
                        glowColor: AppTheme.purple,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.purple.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              child: const Icon(Icons.psychology_rounded, color: AppTheme.purple, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CIRCADIAN CHRONOTYPE',
                                    style: AppTheme.labelBold.copyWith(color: AppTheme.purple, fontFamily: 'Times New Roman'),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Discover your sleep chronotype (Lion, Bear, Wolf, Dolphin) to unlock your body\'s peak energy intervals.',
                                    style: context.bodyMedium.copyWith(fontFamily: 'Times New Roman'),
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.insights_rounded, size: 16),
                                    label: const Text('Analyze Circadian Rhythm', style: TextStyle(fontSize: 12, fontFamily: 'Times New Roman')),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      backgroundColor: AppTheme.purple,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const ChronotypeTestScreen()),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Advanced Clinical Items (Clinical View Only)
                      if (_isClinicalMode) ...[
                        const SizedBox(height: 20),
                        _AdvancedInsightsDeck(sleepProv: sleepProv, period: _period),
                        const SizedBox(height: 20),

                        // Heart Rate Summary Card
                        if (sleepProv.latestHR != null) ...[
                          Row(
                            children: [
                              const Icon(Icons.favorite_rounded, size: 14, color: AppTheme.danger),
                              const SizedBox(width: 6),
                              Text('HEART RATE SUMMARY', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _HRStat('Resting', '${sleepProv.latestHR!.restingHR}', 'bpm', AppTheme.success)),
                              const SizedBox(width: 10),
                              Expanded(child: _HRStat('Average', '${sleepProv.latestHR!.avgHR}', 'bpm', AppTheme.danger)),
                              const SizedBox(width: 10),
                              Expanded(child: _HRStat('Peak', '${sleepProv.latestHR!.maxHR}', 'bpm', AppTheme.amber)),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],

                        // CSV Export
                        Center(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                _exportCSV(sleepProv);
                              },
                              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.royalBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                  border: Border.all(color: AppTheme.royalBlue.withOpacity(0.35)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.download_rounded, color: AppTheme.royalBlue, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Export Medical CSV',
                                      style: context.bodyLarge.copyWith(
                                        color: AppTheme.royalBlue,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Times New Roman',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Clinical Tabs Switcher
                        _buildTabSwitcher(),
                        const SizedBox(height: 12),
                        _buildTabContent(sleepProv, isNight, isWeek, hrv, phase, consistency),
                      ],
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

  Widget _viewTogglePill(String text, bool active) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _isClinicalMode = text == 'Clinical';
          if (!_isClinicalMode) {
            // reset layers in simple mode
            _showHRLayer = false;
            _showSpO2Layer = false;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.royalBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Text(
          text,
          style: context.bodySmall.copyWith(
            color: active ? Colors.white : context.textSecondary,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            fontFamily: 'Times New Roman',
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  Widget _layerFilterChip(String label, bool selected, ValueChanged<bool> onSelected) {
    return FilterChip(
      selected: selected,
      label: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
      labelStyle: TextStyle(color: selected ? Colors.white : context.textSecondary),
      backgroundColor: context.surface.withOpacity(0.4),
      selectedColor: AppTheme.royalBlue,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        side: BorderSide(color: selected ? Colors.transparent : context.border),
      ),
      onSelected: onSelected,
    );
  }

  Widget _legendLine(Color color, String label, {required bool isDashed}) {
    return Row(
      children: [
        if (isDashed)
          Row(
            children: List.generate(
              3,
              (index) => Container(
                width: 5,
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1)),
              ),
            ),
          )
        else
          Container(
            width: 22,
            height: 3,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
        const SizedBox(width: 8),
        Text(
          label,
          style: context.bodySmall.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: 'Times New Roman',
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildChart(SleepProvider sleepProv) {
    if (_period == 'Last Night') {
      return LineChart(
        _buildLastNightData(sleepProv),
        duration: const Duration(milliseconds: 450),
      );
    } else {
      // Week or Month representation as bar chart
      return BarChart(
        _buildWeeklyBarData(sleepProv),
        duration: const Duration(milliseconds: 450),
      );
    }
  }

  LineChartData _buildLastNightData(SleepProvider sleepProv) {
    final stages = sleepProv.stageTimeline;
    final hrs = sleepProv.hrTimeline;

    final List<FlSpot> stageSpots = [];
    final List<FlSpot> hrSpots = [];
    final List<FlSpot> spo2Spots = [];

    for (int i = 0; i < stages.length; i++) {
      stageSpots.add(FlSpot(i.toDouble(), stages[i].stageValue));
      if (i < hrs.length) {
        double normHR = ((hrs[i].bpm - 50) / 50.0).clamp(0.0, 3.0);
        hrSpots.add(FlSpot(i.toDouble(), normHR));
      }
      double mockSpO2 = 95.0 + (i % 3) + (i % 2) * 0.5;
      double normSpO2 = ((mockSpO2 - 95.0) / 5.0).clamp(0.0, 3.0);
      spo2Spots.add(FlSpot(i.toDouble(), normSpO2));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1.0,
        getDrawingHorizontalLine: (value) => FlLine(color: context.border.withOpacity(0.35), strokeWidth: 0.8, dashArray: [4, 4]),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 46,
            getTitlesWidget: (value, meta) {
              final labels = {0.0: 'DEEP', 1.0: 'LIGHT', 2.0: 'REM', 3.0: 'AWAKE'};
              final label = labels[value];
              if (label != null) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    label,
                    style: context.bodySmall.copyWith(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: _isClinicalMode && (_showHRLayer || _showSpO2Layer),
            reservedSize: 42,
            getTitlesWidget: (value, meta) {
              if (_showHRLayer && !_showSpO2Layer) {
                final bpm = (50 + value * 50).round();
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    '$bpm bpm',
                    style: context.bodySmall.copyWith(fontSize: 8, fontWeight: FontWeight.w700, color: AppTheme.danger, fontFamily: 'Times New Roman'),
                  ),
                );
              } else if (_showSpO2Layer && !_showHRLayer) {
                final spo2 = (95 + value * 5).round();
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    '$spo2%',
                    style: context.bodySmall.copyWith(fontSize: 8, fontWeight: FontWeight.w700, color: AppTheme.brightCyan, fontFamily: 'Times New Roman'),
                  ),
                );
              } else {
                return const SizedBox();
              }
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 20,
            interval: 4,
            getTitlesWidget: (value, meta) {
              final times = ['11 PM', '1 AM', '3 AM', '5 AM', '7 AM'];
              int idx = (value / 4).round();
              if (idx >= 0 && idx < times.length) {
                return Text(times[idx], style: context.bodySmall.copyWith(fontSize: 9, fontFamily: 'Times New Roman'));
              }
              return const SizedBox();
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
          if (response != null && response.lineBarSpots != null && response.lineBarSpots!.isNotEmpty) {
            setState(() {
              _selectedChartHour = response.lineBarSpots!.first.spotIndex;
            });
          }
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => const Color(0xFF0F172A).withOpacity(0.95),
          tooltipBorder: BorderSide(color: AppTheme.royalBlue.withOpacity(0.4)),
        ),
      ),
      lineBarsData: [
        if (_showStagesLayer)
          LineChartBarData(
            spots: stageSpots,
            isCurved: true,
            color: AppTheme.royalBlue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [AppTheme.royalBlue.withOpacity(0.2), AppTheme.royalBlue.withOpacity(0.0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        if (_isClinicalMode && _showHRLayer)
          LineChartBarData(
            spots: hrSpots,
            isCurved: true,
            color: AppTheme.danger,
            barWidth: 2,
            dashArray: [5, 5],
            dotData: const FlDotData(show: false),
          ),
        if (_isClinicalMode && _showSpO2Layer)
          LineChartBarData(
            spots: spo2Spots,
            isCurved: true,
            color: AppTheme.brightCyan,
            barWidth: 2,
            dashArray: [3, 3],
            dotData: const FlDotData(show: false),
          ),
      ],
      minY: -0.2,
      maxY: 3.2,
    );
  }

  BarChartData _buildWeeklyBarData(SleepProvider sleepProv) {
    final logs = sleepProv.logs;
    final List<BarChartGroupData> groups = [];

    for (int i = 0; i < logs.length; i++) {
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: logs[i].hours,
            gradient: AppTheme.primaryGradient,
            width: 14,
            borderRadius: BorderRadius.circular(4),
          )
        ],
      ));
    }

    return BarChartData(
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              if (value % 2 == 0) {
                return Text('${value.toInt()}h', style: context.bodySmall.copyWith(fontSize: 8, fontFamily: 'Times New Roman'));
              }
              return const SizedBox();
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              int idx = value.toInt();
              if (idx >= 0 && idx < logs.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(logs[idx].day, style: context.bodySmall.copyWith(fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barGroups: groups,
    );
  }

  Widget _buildSelectedSpotDetails() {
    if (_period != 'Last Night' || _selectedChartHour == null) {
      return const SizedBox();
    }

    final index = _selectedChartHour!;
    final times = ['11:00 PM', '11:30 PM', '12:00 AM', '12:30 AM', '1:00 AM', '1:30 AM', '2:00 AM', '2:30 AM', '3:00 AM', '3:30 AM', '4:00 AM', '4:30 AM', '5:00 AM', '5:30 AM', '6:00 AM', '6:30 AM', '7:00 AM'];
    final timeStr = index < times.length ? times[index] : '7:00 AM';

    final stages = ['Light Sleep', 'Light Sleep', 'Deep Sleep', 'Deep Sleep', 'REM Sleep', 'REM Sleep', 'Light Sleep', 'Light Sleep', 'Deep Sleep', 'Deep Sleep', 'REM Sleep', 'REM Sleep', 'Light Sleep', 'Light Sleep', 'Awake', 'Awake', 'Awake'];
    final stageStr = index < stages.length ? stages[index] : 'Light Sleep';

    final stageColor = stageStr == 'Deep Sleep'
        ? AppTheme.royalBlue
        : stageStr == 'REM Sleep'
            ? AppTheme.brightCyan
            : stageStr == 'Light Sleep'
                ? AppTheme.purple
                : AppTheme.warning;

    final hr = 54 + (index * 2) % 15;
    final spo2 = 97 + (index % 3);

    String clinicalNote = "";
    if (stageStr == 'Deep Sleep') {
      clinicalNote = "Optimal heart rate dip detected. Active somatic repair and growth hormone release.";
    } else if (stageStr == 'REM Sleep') {
      clinicalNote = "High autonomic variability. Active cognitive consolidation and dreaming.";
    } else if (stageStr == 'Light Sleep') {
      clinicalNote = "Stable transition stage. Prepares body for deep cycles.";
    } else {
      clinicalNote = "Brief micro-arousal. Normal sleep cycle transition.";
    }

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface.withOpacity(0.65),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: context.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isClinicalMode ? 'CLINICAL TELEMETRY' : 'SLEEP STATE DETAILS',
                style: AppTheme.labelBold.copyWith(fontSize: 9, color: AppTheme.brightCyan, fontFamily: 'Times New Roman'),
              ),
              Text(
                timeStr,
                style: context.bodySmall.copyWith(fontWeight: FontWeight.bold, color: context.textSecondary, fontFamily: 'Times New Roman'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_isClinicalMode)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _telemetryGauge('STAGE', stageStr, stageColor, Icons.donut_large_rounded, stageStr == 'Deep Sleep' ? 0.9 : (stageStr == 'REM Sleep' ? 0.7 : 0.4)),
                _telemetryGauge('HEART RATE', '$hr bpm', AppTheme.danger, Icons.favorite_rounded, hr / 120.0),
                _telemetryGauge('SpO₂', '$spo2%', AppTheme.brightCyan, Icons.bubble_chart_rounded, (spo2 - 90) / 10.0),
              ],
            )
          else
            Row(
              children: [
                _telemetryGauge('STAGE', stageStr, stageColor, Icons.donut_large_rounded, 0.7),
              ],
            ),
          const SizedBox(height: 12),
          const Divider(color: AppTheme.glassBorder, height: 1),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.psychology_alt_rounded, color: AppTheme.purple, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isClinicalMode
                      ? clinicalNote
                      : (stageStr == 'Deep Sleep'
                          ? 'This is the most restorative stage of sleep where your brain recovers, repairs tissue, and releases growth hormone.'
                          : stageStr == 'REM Sleep'
                              ? 'During REM sleep, your brain is active processing memories, dreams, emotions, and learning.'
                              : stageStr == 'Light Sleep'
                                  ? 'Light sleep helps transition your body between deep sleep phases and wakefulness.'
                                  : 'Brief awakening periods are normal transitions between your natural sleep cycles.'),
                  style: context.bodySmall.copyWith(
                    fontSize: 11,
                    color: context.textSecondary,
                    height: 1.4,
                    fontFamily: 'Times New Roman',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _telemetryGauge(String label, String value, Color color, IconData icon, double progress) {
    return Expanded(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 3,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              Icon(icon, size: 14, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 11,
              fontFamily: 'Times New Roman',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleInsightsCard(BuildContext context) {
    final sleepProv = context.watch<SleepProvider>();
    String recommendation = "Great sleep! Try to maintain this exact bedtime consistency to optimize your morning alertness.";
    IconData recIcon = Icons.check_circle_outline_rounded;
    Color recColor = AppTheme.success;

    if (sleepProv.habits.caffeine > 0) {
      recommendation = "Caffeine logged today may have delayed your REM onset. Try stopping caffeine 10 hours before sleep.";
      recIcon = Icons.coffee_rounded;
      recColor = AppTheme.warning;
    } else if (sleepProv.habits.exercise) {
      recommendation = "Excellent work exercising today! It helped boost your Deep Sleep duration by an estimated 15%.";
      recIcon = Icons.directions_run_rounded;
      recColor = AppTheme.brightCyan;
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      glowColor: recColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_alt_rounded, color: AppTheme.purple, size: 20),
              const SizedBox(width: 8),
              Text(
                'AI SLEEP INSIGHT',
                style: AppTheme.labelBold.copyWith(color: AppTheme.purple, fontFamily: 'Times New Roman'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            recommendation,
            style: context.bodyMedium.copyWith(height: 1.4, color: context.textPrimary, fontFamily: 'Times New Roman'),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: recColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: recColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(recIcon, color: recColor, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tip: Keeping a consistent schedule (±15 mins) is the single most effective way to improve sleep depth.',
                    style: context.bodySmall.copyWith(color: context.textSecondary, fontSize: 11, fontFamily: 'Times New Roman'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _HRStat(String label, String value, String unit, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      glowColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.bodySmall.copyWith(fontSize: 10, fontFamily: 'Times New Roman')),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: context.headlineMedium.copyWith(color: color, fontWeight: FontWeight.w900, fontFamily: 'Times New Roman')),
              const SizedBox(width: 4),
              Text(unit, style: context.bodySmall.copyWith(fontFamily: 'Times New Roman')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    final tabs = ['Diagnosis', 'Trends', 'Recommendations'];
    final tabColors = [AppTheme.brightCyan, AppTheme.purple, AppTheme.success];
    return GlassCard(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isActive = _activeTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _activeTab = i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? tabColors[i].withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? tabColors[i].withOpacity(0.3) : Colors.transparent,
                  ),
                ),
                child: Center(
                  child: Text(
                    tabs[i],
                    style: context.bodySmall.copyWith(
                      color: isActive ? tabColors[i] : context.textMuted,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      fontFamily: 'Times New Roman',
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent(SleepProvider sleepProv, bool isNight, bool isWeek, int hrv, int phase, int consistency) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
      child: Container(
        key: ValueKey(_activeTab),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surface.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border),
        ),
        child: _activeTab == 0
            ? _buildDiagnosisTab(isNight, isWeek, hrv, phase, consistency, sleepProv)
            : _activeTab == 1
                ? _buildTrendTab(isNight, isWeek)
                : _buildRecommendationsTab(isNight, isWeek),
      ),
    );
  }

  Widget _buildDiagnosisTab(bool isNight, bool isWeek, int hrv, int phase, int consistency, SleepProvider sleepProv) {
    String headline = isNight
        ? 'Autonomic recovery is stable'
        : isWeek
            ? 'Autonomic stabilization is optimal'
            : 'Sleep architecture fully consolidated';

    String body = isNight
        ? 'High physiological stability was detected during slow-wave phases, accompanied by normal HRV dip cycles.'
        : 'Weekly analysis indicates solid circadian alignment with low sleep-onset latency metrics.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(headline, style: context.titleMedium.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
        const SizedBox(height: 8),
        Text(body, style: context.bodyMedium.copyWith(fontFamily: 'Times New Roman')),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _correlationItem('HRV Baseline', '$hrv ms', AppTheme.success),
            _correlationItem('Phase Shift', '+$phase min', AppTheme.warning),
            _correlationItem('Consistency', '$consistency%', AppTheme.brightCyan),
          ],
        ),
      ],
    );
  }

  Widget _buildTrendTab(bool isNight, bool isWeek) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Sleep Trends', style: context.titleMedium.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
        const SizedBox(height: 8),
        Text(
          'Your sleep duration consistency has improved by 14% compared to last week. Total deep sleep is up by 42 minutes.',
          style: context.bodyMedium.copyWith(fontFamily: 'Times New Roman'),
        ),
      ],
    );
  }

  Widget _buildRecommendationsTab(bool isNight, bool isWeek) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Circadian Recommendations', style: context.titleMedium.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
        const SizedBox(height: 8),
        Text(
          'Try shifting bedtime 15 minutes earlier to fully leverage the somatic repair window (11:00 PM - 2:00 AM). Avoid blue screens from 9:30 PM.',
          style: context.bodyMedium.copyWith(fontFamily: 'Times New Roman'),
        ),
      ],
    );
  }

  Widget _correlationItem(String label, String value, Color statusColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.bodySmall.copyWith(fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
        const SizedBox(height: 4),
        Text(value, style: context.bodyLarge.copyWith(color: statusColor, fontWeight: FontWeight.w900, fontFamily: 'Times New Roman')),
      ],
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

class _InsightMiniCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final double percentage;

  const _InsightMiniCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  value: percentage.clamp(0.0, 1.0),
                  strokeWidth: 3.5,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppTheme.headlineMedium.copyWith(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontFamily: 'Times New Roman',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppTheme.bodySmall.copyWith(
              fontSize: 8.5,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
              fontFamily: 'Times New Roman',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AdvancedInsightsDeck extends StatelessWidget {
  final SleepProvider sleepProv;
  final String period;

  const _AdvancedInsightsDeck({required this.sleepProv, required this.period});

  @override
  Widget build(BuildContext context) {
    int sleepScoreVal = sleepProv.sleepScore;
    int efficiencyVal = sleepProv.logs.isNotEmpty ? sleepProv.logs.last.efficiency : 88;
    int restorativePct = 42;

    if (period == 'Week') {
      if (sleepProv.logs.isNotEmpty) {
        sleepScoreVal = (sleepProv.logs.map((l) => l.score).reduce((a, b) => a + b) / sleepProv.logs.length).round();
        efficiencyVal = sleepProv.averageEfficiency;
      } else {
        sleepScoreVal = 82;
        efficiencyVal = 88;
      }
      restorativePct = 46;
    } else if (period == 'Month') {
      sleepScoreVal = 86; // Month average score
      efficiencyVal = 91; // Month average efficiency
      restorativePct = 45; // Month average restorative pct
    } else {
      // Last Night
      sleepScoreVal = sleepProv.sleepScore;
      if (sleepProv.logs.isNotEmpty) {
        efficiencyVal = sleepProv.logs.last.efficiency;
        final latestHours = sleepProv.logs.last.hours;
        restorativePct = (((1.8 + 1.65) / latestHours) * 100).round().clamp(10, 100);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.analytics_outlined, size: 14, color: AppTheme.brightCyan),
            const SizedBox(width: 6),
            Text('ADVANCED INSIGHTS DECK', style: AppTheme.labelBold.copyWith(fontFamily: 'Times New Roman')),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: Row(
            children: [
              Expanded(
                child: _InsightMiniCard(
                  title: 'Sleep Score',
                  value: '$sleepScoreVal',
                  icon: Icons.star_rounded,
                  color: AppTheme.royalBlue,
                  percentage: sleepScoreVal / 100.0,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightMiniCard(
                  title: 'Efficiency',
                  value: '$efficiencyVal%',
                  icon: Icons.flash_on_rounded,
                  color: AppTheme.purple,
                  percentage: efficiencyVal / 100.0,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightMiniCard(
                  title: 'Restorative',
                  value: '$restorativePct%',
                  icon: Icons.healing_rounded,
                  color: AppTheme.brightCyan,
                  percentage: restorativePct / 100.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
