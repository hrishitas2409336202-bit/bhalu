import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../widgets/gradient_button.dart';
import 'health_permission_screen.dart';

class BaselineMetricsScreen extends StatefulWidget {
  const BaselineMetricsScreen({super.key});

  @override
  State<BaselineMetricsScreen> createState() => _BaselineMetricsScreenState();
}

class _BaselineMetricsScreenState extends State<BaselineMetricsScreen>
    with TickerProviderStateMixin {
  double _height = 170.0;
  double _weight = 70.0;
  int _age = 25;
  String _gender = 'male';
  int _activeBmiTab = 0;

  late AnimationController _entryController;
  late AnimationController _bmiController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _bmiAnim;

  late TextEditingController _heightController;
  late TextEditingController _weightController;

  double get _bmi => _weight / ((_height / 100) * (_height / 100));
  double get _bmiNorm => ((_bmi - 10) / 30).clamp(0.0, 1.0);

  double get _bodyFatEstimate {
    final base = 1.20 * _bmi + 0.23 * _age;
    return _gender == 'male' ? base - 16.2 : base - 5.4;
  }

  double get _lbm => _weight * (1.0 - (_bodyFatEstimate.clamp(2.0, 60.0) / 100.0));

  double get _bmr {
    if (_gender == 'male') {
      return 10.0 * _weight + 6.25 * _height - 5.0 * _age + 5.0;
    } else {
      return 10.0 * _weight + 6.25 * _height - 5.0 * _age - 161.0;
    }
  }

  double get _tdee => _bmr * 1.375;

  String get _bmiCategory {
    if (_bmi < 18.5) return 'Underweight';
    if (_bmi < 25) return 'Normal';
    if (_bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color get _bmiColor {
    if (_bmi < 18.5) return AppTheme.warning;
    if (_bmi < 25) return AppTheme.success;
    if (_bmi < 30) return AppTheme.amber;
    return AppTheme.danger;
  }

  String get _bmiAdvice {
    if (_bmi < 18.5) return 'Consider increasing caloric intake & strength training.';
    if (_bmi < 25) return 'Your weight is in a healthy range. Keep it up!';
    if (_bmi < 30) return 'Light cardio and sleep consistency can help reduce weight.';
    return 'Consult a physician. Sleep quality may be significantly affected.';
  }

  // Ideal weight range for given height (gender-specific Devine range +/- 10%)
  String get _idealRange {
    final ibw = _gender == 'male'
        ? 50.0 + 2.3 * ((_height - 152.4) / 2.54)
        : 45.5 + 2.3 * ((_height - 152.4) / 2.54);
    final low = (ibw * 0.9).round();
    final high = (ibw * 1.1).round();
    return '$low – $high kg';
  }

  @override
  void initState() {
    super.initState();
    _heightController = TextEditingController(text: _height.round().toString());
    _weightController = TextEditingController(text: _weight.round().toString());

    _entryController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _bmiController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnim =
        CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));
    _bmiAnim =
        CurvedAnimation(parent: _bmiController, curve: Curves.easeOutCubic);
    _entryController.forward();
    _bmiController.forward();
  }

  void _refreshBmi() {
    _bmiController
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _entryController.dispose();
    _bmiController.dispose();
    super.dispose();
  }

  void _confirmMetrics() {
    HapticFeedback.mediumImpact();
    context.read<AppStateProvider>().updateMetrics(
          height: _height,
          weight: _weight,
        );
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HealthPermissionScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Ambient blobs
          Positioned(
            top: -100, left: -80,
            child: _Blob(color: AppTheme.royalBlue, size: 320, opacity: 0.07),
          ),
          Positioned(
            bottom: 0, right: -60,
            child: _Blob(color: AppTheme.brightCyan, size: 250, opacity: 0.05),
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
                            icon: Icon(Icons.arrow_back_rounded, color: Theme.of(context).textTheme.bodyMedium?.color),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      // ─── HEADER ────────────────────────────────────
                      _buildHeader(),
                      const SizedBox(height: 28),

                      // ─── BODY PROFILE CARDS (age + gender) ─────────
                      Row(
                        children: [
                          Expanded(child: _AgeCard(age: _age, onChanged: (v) => setState(() => _age = v))),
                          const SizedBox(width: 12),
                          Expanded(child: _GenderCard(selected: _gender, onChanged: (v) => setState(() => _gender = v))),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ─── HEIGHT ─────────────────────────────────────
                      _MetricSliderCard(
                        label: 'HEIGHT',
                        icon: Icons.height_rounded,
                        value: _height,
                        min: 140,
                        max: 220,
                        divisions: 80,
                        unit: 'cm',
                        color: AppTheme.royalBlue,
                        controller: _heightController,
                        minLabel: '140 cm',
                        maxLabel: '220 cm',
                        onChanged: (v) {
                          setState(() {
                            _height = v;
                            _heightController.text = v.round().toString();
                          });
                          _refreshBmi();
                        },
                        onTextChanged: (text) {
                          final v = double.tryParse(text);
                          if (v != null && v >= 140 && v <= 220) {
                            setState(() {
                              _height = v;
                            });
                            _refreshBmi();
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // ─── WEIGHT ─────────────────────────────────────
                      _MetricSliderCard(
                        label: 'WEIGHT',
                        icon: Icons.monitor_weight_rounded,
                        value: _weight,
                        min: 30,
                        max: 200,
                        divisions: 170,
                        unit: 'kg',
                        color: AppTheme.brightCyan,
                        controller: _weightController,
                        minLabel: '30 kg',
                        maxLabel: '200 kg',
                        onChanged: (v) {
                          setState(() {
                            _weight = v;
                            _weightController.text = v.round().toString();
                          });
                          _refreshBmi();
                        },
                        onTextChanged: (text) {
                          final v = double.tryParse(text);
                          if (v != null && v >= 30 && v <= 200) {
                            setState(() {
                              _weight = v;
                            });
                            _refreshBmi();
                          }
                        },
                      ),
                      const SizedBox(height: 20),

                      // ─── BMI CARD ───────────────────────────────────
                      _buildBmiCard(),
                      const SizedBox(height: 20),

                      // ─── BODY STATS SUMMARY ─────────────────────────
                      _buildStatsSummary(),
                      const SizedBox(height: 32),

                      GradientButton(
                        text: 'Save & Continue',
                        onPressed: _confirmMetrics,
                      ),
                      const SizedBox(height: 12),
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

  Widget _buildHeader() {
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
              child: const Text(
                'STEP 03',
                style: TextStyle(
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
            'Baseline Metrics',
            style: AppTheme.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 26,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter your measurements for personalized AI tracking',
          style: AppTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildBmiCard() {
    return AnimatedBuilder(
      animation: _bmiAnim,
      builder: (_, __) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _bmiColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: _bmiColor.withOpacity(0.25)),
                boxShadow: [
                  BoxShadow(
                    color: _bmiColor.withOpacity(0.1),
                    blurRadius: 24,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tab Switcher
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: context.surface.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: context.border),
                    ),
                    child: Row(
                      children: [
                        _buildBmiTabItem(0, 'BMI'),
                        _buildBmiTabItem(1, 'Body Fat & LBM'),
                        _buildBmiTabItem(2, 'Metabolism'),
                      ],
                    ),
                  ),

                  if (_activeBmiTab == 0) ...[
                    // ─── BMI VIEW ───
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _bmiColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.analytics_rounded,
                              color: _bmiColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'BMI',
                                    style: AppTheme.labelBold.copyWith(
                                        color: AppTheme.textMuted, fontSize: 9),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'BODY MASS INDEX',
                                    style: AppTheme.labelBold.copyWith(
                                        color: AppTheme.textMuted,
                                        fontSize: 9,
                                        letterSpacing: 1.2),
                                  ),
                                ],
                              ),
                              Text(
                                'Calculated from height & weight',
                                style: AppTheme.bodySmall.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ShaderMask(
                              shaderCallback: (b) => LinearGradient(
                                colors: [_bmiColor, _bmiColor.withOpacity(0.7)],
                              ).createShader(b),
                              child: Text(
                                _bmi.toStringAsFixed(1),
                                style: AppTheme.scoreText.copyWith(
                                  fontSize: 36,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: _bmiColor.withOpacity(0.2),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusFull),
                                border: Border.all(
                                    color: _bmiColor.withOpacity(0.5)),
                              ),
                              child: Text(
                                _bmiCategory,
                                style: AppTheme.labelBold.copyWith(
                                    color: _bmiColor, fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Gradient scale bar with animated needle
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            height: 10,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 185,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.royalBlue.withOpacity(0.7),
                                          AppTheme.warning.withOpacity(0.8),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 65,
                                  child: Container(color: AppTheme.success),
                                ),
                                Expanded(
                                  flex: 50,
                                  child: Container(color: AppTheme.amber),
                                ),
                                Expanded(
                                  flex: 200,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.danger.withOpacity(0.7),
                                          AppTheme.danger,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: -5,
                          left: (MediaQuery.of(context).size.width -
                                      (MediaQuery.of(context).size.width >
                                              600
                                          ? 64
                                          : 40) -
                                      40) *
                                  _bmiNorm *
                                  _bmiAnim.value -
                              6,
                          child: Container(
                            width: 12,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: [
                                BoxShadow(
                                  color: _bmiColor.withOpacity(0.6),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ScaleLabel(text: '10', sub: 'Low'),
                        _ScaleLabel(text: '18.5', sub: 'Under'),
                        _ScaleLabel(text: '25', sub: 'Normal'),
                        _ScaleLabel(text: '30', sub: 'Over'),
                        _ScaleLabel(text: '40+', sub: 'Obese'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // AI advice
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _bmiColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(
                            color: _bmiColor.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.auto_awesome_rounded,
                                color: Colors.white, size: 12),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _bmiAdvice,
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textSecondary,
                                height: 1.5,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_activeBmiTab == 1) ...[
                    // ─── BODY FAT & LBM VIEW ───
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildDoubleMetricCol(
                          'EST. BODY FAT',
                          '${_bodyFatEstimate.toStringAsFixed(1)}%',
                          AppTheme.purple,
                          'Lean body mass metric helper',
                        ),
                        _buildDoubleMetricCol(
                          'LEAN BODY MASS',
                          '${_lbm.toStringAsFixed(1)} kg',
                          AppTheme.brightCyan,
                          'Structural weight without fat tissue',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 12,
                        child: Row(
                          children: [
                            Expanded(
                              flex: (_lbm * 10).round().clamp(1, 1000),
                              child: Container(
                                color: AppTheme.brightCyan,
                              ),
                            ),
                            Expanded(
                              flex: ((_weight - _lbm) * 10).round().clamp(1, 1000),
                              child: Container(
                                color: AppTheme.purple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Lean Mass (${_lbm.toStringAsFixed(0)}kg)', style: context.bodySmall.copyWith(color: AppTheme.brightCyan, fontSize: 10)),
                        Text('Fat Mass (${(_weight - _lbm).toStringAsFixed(0)}kg)', style: context.bodySmall.copyWith(color: AppTheme.purple, fontSize: 10)),
                      ],
                    ),
                  ] else ...[
                    // ─── METABOLISM & CALORIES VIEW ───
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildDoubleMetricCol(
                          'BASAL METABOLIC RATE',
                          '${_bmr.round()} kcal',
                          AppTheme.amber,
                          'Calories burned at rest',
                        ),
                        _buildDoubleMetricCol(
                          'DAILY ENERGY EXP.',
                          '${_tdee.round()} kcal',
                          AppTheme.success,
                          'TDEE (Light Activity multiplier)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.amber.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.amber.withOpacity(0.15)),
                      ),
                      child: Text(
                        'Your BMR indicates your body needs ${_bmr.round()} calories daily just to sustain core biological functions. To maintain weight with light activity, aim for ${_tdee.round()} kcal.',
                        style: context.bodySmall.copyWith(height: 1.4, fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBmiTabItem(int index, String label) {
    final active = _activeBmiTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() => _activeBmiTab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppTheme.royalBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Center(
            child: Text(
              label,
              style: context.bodySmall.copyWith(
                color: active ? Colors.white : context.textSecondary,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoubleMetricCol(String label, String value, Color color, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelBold.copyWith(fontSize: 8, color: context.textMuted)),
        const SizedBox(height: 4),
        Text(value, style: AppTheme.metricValue.copyWith(fontSize: 22, color: color)),
        const SizedBox(height: 2),
        Text(sub, style: context.bodySmall.copyWith(fontSize: 9)),
      ],
    );
  }


  Widget _buildStatsSummary() {
    final bmi = _bmi;
    final heightM = _height / 100;
    final ibw = _gender == 'male'
        ? 50 + 2.3 * ((_height - 152.4) / 2.54)
        : 45.5 + 2.3 * ((_height - 152.4) / 2.54);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827).withOpacity(0.55),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bar_chart_rounded,
                      size: 14, color: AppTheme.brightCyan),
                  const SizedBox(width: 6),
                  Text('BODY STATS SUMMARY',
                      style: AppTheme.labelBold),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'BMI',
                      value: bmi.toStringAsFixed(1),
                      color: _bmiColor,
                      icon: Icons.analytics_outlined,
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Ideal Weight',
                      value: _idealRange,
                      color: AppTheme.success,
                      icon: Icons.star_outline_rounded,
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Ideal Body Wt',
                      value: '${ibw.round()} kg',
                      color: AppTheme.royalBlue,
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── SUBWIDGETS ──────────────────────────────────────────────────────────────

class _AgeCard extends StatelessWidget {
  final int age;
  final ValueChanged<int> onChanged;

  const _AgeCard({required this.age, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.purple.withOpacity(0.08),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.purple.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.cake_outlined,
                      color: AppTheme.purple, size: 16),
                  const SizedBox(width: 6),
                  Text('AGE',
                      style: AppTheme.labelBold.copyWith(
                          color: AppTheme.purple, fontSize: 9)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleBtn(
                    icon: Icons.remove,
                    color: AppTheme.purple,
                    onTap: () {
                      if (age > 10) onChanged(age - 1);
                    },
                  ),
                  Column(
                    children: [
                      Text(
                        '$age',
                        style: AppTheme.metricValue.copyWith(
                          fontSize: 28,
                          color: AppTheme.purple,
                        ),
                      ),
                      Text('years',
                          style: AppTheme.bodySmall.copyWith(fontSize: 10)),
                    ],
                  ),
                  _CircleBtn(
                    icon: Icons.add,
                    color: AppTheme.purple,
                    onTap: () {
                      if (age < 99) onChanged(age + 1);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _GenderCard({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.pink.withOpacity(0.07),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.pink.withOpacity(0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded,
                      color: AppTheme.pink, size: 16),
                  const SizedBox(width: 6),
                  Text('GENDER',
                      style: AppTheme.labelBold
                          .copyWith(color: AppTheme.pink, fontSize: 9)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _GenderBtn(
                          label: '♂ Male',
                          id: 'male',
                          selected: selected,
                          onTap: onChanged)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _GenderBtn(
                          label: '♀ Female',
                          id: 'female',
                          selected: selected,
                          onTap: onChanged)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderBtn extends StatelessWidget {
  final String label;
  final String id;
  final String selected;
  final ValueChanged<String> onTap;

  const _GenderBtn({
    required this.label,
    required this.id,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = id == selected;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap(id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(
              color:
                  isSelected ? Colors.transparent : AppTheme.glassBorder),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: isSelected ? Colors.white : AppTheme.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricSliderCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String unit;
  final Color color;
  final TextEditingController controller;
  final String minLabel;
  final String maxLabel;
  final ValueChanged<double> onChanged;
  final ValueChanged<String> onTextChanged;

  const _MetricSliderCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.unit,
    required this.color,
    required this.controller,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pct = ((value - min) / (max - min)).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              // Top row: label + interactive value field
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, color: color, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        label,
                        style: AppTheme.labelBold.copyWith(
                            color: color, fontSize: 9, letterSpacing: 1.2),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 70,
                        child: TextField(
                          controller: controller,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.right,
                          style: AppTheme.metricValue.copyWith(
                            fontSize: 22,
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: onTextChanged,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        unit,
                        style: AppTheme.bodySmall.copyWith(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Slim progress indicator bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Container(
                        height: 4, color: AppTheme.cardDark),
                    FractionallySizedBox(
                      widthFactor: pct,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              colors: [color, color.withOpacity(0.6)]),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Slider
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: color,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: color,
                  overlayColor: color.withOpacity(0.15),
                  trackHeight: 0,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 10),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 20),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    onChanged(v);
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(minLabel, style: AppTheme.bodySmall.copyWith(fontSize: 10)),
                  Text(maxLabel, style: AppTheme.bodySmall.copyWith(fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(fontSize: 9),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ScaleLabel extends StatelessWidget {
  final String text;
  final String sub;

  const _ScaleLabel({required this.text, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(text,
            style: AppTheme.bodySmall.copyWith(
                fontSize: 9, fontWeight: FontWeight.w600)),
        Text(sub,
            style: AppTheme.bodySmall
                .copyWith(fontSize: 8, color: AppTheme.textMuted)),
      ],
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _Blob({required this.color, required this.size, required this.opacity});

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
            blurRadius: size * 0.65,
            spreadRadius: size * 0.18,
          ),
        ],
      ),
    );
  }
}
