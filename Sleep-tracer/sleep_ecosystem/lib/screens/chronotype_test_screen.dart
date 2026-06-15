import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ChronotypeTestScreen extends StatefulWidget {
  const ChronotypeTestScreen({super.key});

  @override
  State<ChronotypeTestScreen> createState() => _ChronotypeTestScreenState();
}

class _ChronotypeTestScreenState extends State<ChronotypeTestScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  String? _selectedChronotype;

  final List<String> _answers = [];

  final List<Question> _questions = [
    Question(
      title: 'What is your ideal natural wake-up time?',
      options: [
        Option(label: '5:00 AM – 6:30 AM', value: 'lion'),
        Option(label: '7:00 AM – 8:30 AM', value: 'bear'),
        Option(label: '9:00 AM – 11:00 AM', value: 'wolf'),
        Option(label: 'Varies wildly / Insomnia', value: 'dolphin'),
      ],
    ),
    Question(
      title: 'When do you feel most alert and mentally sharp?',
      options: [
        Option(label: 'Early Morning (8 AM – 11 AM)', value: 'lion'),
        Option(label: 'Late Morning to Early Afternoon', value: 'bear'),
        Option(label: 'Late Evening / Night (7 PM – 11 PM)', value: 'wolf'),
        Option(label: 'Spurt bursts throughout the day', value: 'dolphin'),
      ],
    ),
    Question(
      title: 'How easily do you fall asleep?',
      options: [
        Option(label: 'Within 5 minutes of hitting the pillow', value: 'lion'),
        Option(label: 'Takes 15-20 minutes, very stable', value: 'bear'),
        Option(label: 'Takes 45+ minutes, I wake up late', value: 'wolf'),
        Option(label: 'Very light sleeper, toss & turn often', value: 'dolphin'),
      ],
    ),
    Question(
      title: 'When does afternoon fatigue hit you hardest?',
      options: [
        Option(label: 'Around 1:00 PM – 2:00 PM', value: 'lion'),
        Option(label: 'Around 3:00 PM – 4:00 PM', value: 'bear'),
        Option(label: 'Hardly hits until late evening', value: 'wolf'),
        Option(label: 'Unpredictable fluctuations', value: 'dolphin'),
      ],
    ),
  ];

  void _answerQuestion(String value) {
    HapticFeedback.lightImpact();
    _answers.add(value);
    if (_currentStep < _questions.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Calculate chronotype result
      final lionCount = _answers.where((a) => a == 'lion').length;
      final bearCount = _answers.where((a) => a == 'bear').length;
      final wolfCount = _answers.where((a) => a == 'wolf').length;
      final dolphinCount = _answers.where((a) => a == 'dolphin').length;

      String finalType = 'bear'; // default
      int maxVal = bearCount;

      if (lionCount > maxVal) {
        finalType = 'lion';
        maxVal = lionCount;
      }
      if (wolfCount > maxVal) {
        finalType = 'wolf';
        maxVal = wolfCount;
      }
      if (dolphinCount > maxVal) {
        finalType = 'dolphin';
        maxVal = dolphinCount;
      }

      setState(() {
        _selectedChronotype = finalType;
      });
    }
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentStep = 0;
      _answers.clear();
      _selectedChronotype = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: context.background,
      appBar: AppBar(
        title: Text(
          _selectedChronotype == null ? 'Chronotype Assessment' : 'Your Circadian Profile',
          style: context.titleLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 32 : 20,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selectedChronotype == null)
                _buildQuestionnaire()
              else
                _buildResults(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionnaire() {
    final q = _questions[_currentStep];
    final progress = (_currentStep + 1) / _questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: AppTheme.royalBlue,
                  backgroundColor: context.border,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_currentStep + 1}/${_questions.length}',
              style: context.bodySmall.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 32),

        // Question Card
        GlassCard(
          glowColor: AppTheme.purple,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QUESTION 0${_currentStep + 1}',
                style: AppTheme.labelBold.copyWith(color: AppTheme.purple),
              ),
              const SizedBox(height: 12),
              Text(
                q.title,
                style: context.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Options List
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: q.options.length,
          itemBuilder: (context, idx) {
            final opt = q.options[idx];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () => _answerQuestion(opt.value),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: context.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: context.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.royalBlue, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + idx),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.royalBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          opt.label,
                          style: context.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppTheme.royalBlue),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final type = _selectedChronotype!;
    String name = 'Bear';
    String description = '';
    IconData icon = Icons.circle;
    Color color = AppTheme.success;
    List<CircadianEvent> routine = [];

    if (type == 'lion') {
      name = 'LION (Early Riser)';
      icon = Icons.wb_sunny_rounded;
      color = AppTheme.amber;
      description = 'You wake up early naturally with high energy. Your productivity peaks in the morning and drops off early evening.';
      routine = [
        CircadianEvent('6:00 AM', 'Wake up & light walk', Icons.directions_walk_rounded, AppTheme.amber),
        CircadianEvent('8:00 AM', 'Peak cognitive work slot', Icons.psychology_rounded, AppTheme.purple),
        CircadianEvent('10:00 AM', 'First cup of coffee (delay caffeine)', Icons.coffee_rounded, AppTheme.warning),
        CircadianEvent('2:00 PM', 'Afternoon slump — stretch/walk', Icons.self_improvement_rounded, AppTheme.brightCyan),
        CircadianEvent('5:00 PM', 'Workout & recovery', Icons.fitness_center_rounded, AppTheme.pink),
        CircadianEvent('9:00 PM', 'Wind-down begins / Melatonin release', Icons.bedtime_rounded, AppTheme.royalBlue),
      ];
    } else if (type == 'bear') {
      name = 'BEAR (Solar Follower)';
      icon = Icons.terrain_rounded;
      color = AppTheme.success;
      description = 'Your cycle matches the solar pattern. You transition smoothly, peak mid-day, and need solid 8 hours of sleep.';
      routine = [
        CircadianEvent('7:00 AM', 'Wake up & bright light exposure', Icons.wb_sunny_rounded, AppTheme.amber),
        CircadianEvent('9:30 AM', 'Morning focus session', Icons.psychology_rounded, AppTheme.purple),
        CircadianEvent('11:00 AM', 'Optimal caffeine window', Icons.coffee_rounded, AppTheme.warning),
        CircadianEvent('3:00 PM', 'Admin tasks & minor review', Icons.fact_check_rounded, AppTheme.brightCyan),
        CircadianEvent('6:00 PM', 'Peak cardiovascular exercise', Icons.directions_run_rounded, AppTheme.pink),
        CircadianEvent('10:00 PM', 'Melatonin starts / Deep wind-down', Icons.bedtime_rounded, AppTheme.royalBlue),
      ];
    } else if (type == 'wolf') {
      name = 'WOLF (Night Owl)';
      icon = Icons.nightlight_round;
      color = AppTheme.purple;
      description = 'You struggle in mornings and hit peak creativity and cognitive performance late afternoon and evening.';
      routine = [
        CircadianEvent('8:30 AM', 'Delayed wake up / Cold shower', Icons.shower_rounded, AppTheme.brightCyan),
        CircadianEvent('12:00 PM', 'First coffee & light tasks', Icons.coffee_rounded, AppTheme.warning),
        CircadianEvent('3:00 PM', 'Peak afternoon productivity', Icons.psychology_rounded, AppTheme.purple),
        CircadianEvent('6:00 PM', 'Creative focus & side projects', Icons.brush_rounded, AppTheme.amber),
        CircadianEvent('7:30 PM', 'Evening workout', Icons.fitness_center_rounded, AppTheme.pink),
        CircadianEvent('11:30 PM', 'Late night wind-down routine', Icons.bedtime_rounded, AppTheme.royalBlue),
      ];
    } else if (type == 'dolphin') {
      name = 'DOLPHIN (Light Sleeper)';
      icon = Icons.water_rounded;
      color = AppTheme.brightCyan;
      description = 'You are a light sleeper, prone to anxiety or night waking, with high intellect and scattered energy spikes.';
      routine = [
        CircadianEvent('6:30 AM', 'Wake up & immediate hydration', Icons.water_drop_rounded, AppTheme.brightCyan),
        CircadianEvent('9:00 AM', 'Light walk for cortisol balance', Icons.wb_sunny_rounded, AppTheme.amber),
        CircadianEvent('10:30 AM', 'Deep complex tasks only', Icons.psychology_rounded, AppTheme.purple),
        CircadianEvent('2:00 PM', 'Calming tea (avoid coffee completely)', Icons.emoji_food_beverage_rounded, AppTheme.success),
        CircadianEvent('6:00 PM', 'Mindful yoga / Breathwork', Icons.self_improvement_rounded, AppTheme.pink),
        CircadianEvent('9:30 PM', 'Complete screen cutoff / Hot bath', Icons.bathtub_rounded, AppTheme.royalBlue),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.12),
                  boxShadow: AppTheme.glowShadow(color, blur: 24),
                ),
                child: Icon(icon, color: color, size: 54),
              ),
              const SizedBox(height: 16),
              ShaderMask(
                shaderCallback: (b) => LinearGradient(colors: [color, color.withOpacity(0.75)]).createShader(b),
                child: Text(
                  name,
                  style: AppTheme.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  description,
                  style: context.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // CIRCADIAN TIMELINE
        Text(
          'YOUR CIRCADIAN SCHEDULE',
          style: AppTheme.labelBold.copyWith(color: color),
        ),
        const SizedBox(height: 12),

        GlassCard(
          glowColor: color,
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: routine.length,
            itemBuilder: (context, idx) {
              final ev = routine[idx];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      decoration: BoxDecoration(
                        color: ev.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ev.time,
                        style: TextStyle(
                          color: ev.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 9,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.surface.withOpacity(0.6),
                      ),
                      child: Icon(ev.icon, color: ev.color, size: 16),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        ev.label,
                        style: context.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retake Quiz'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  side: BorderSide(color: context.border),
                ),
                onPressed: _reset,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Apply Routine'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.pop(context, type);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class Question {
  final String title;
  final List<Option> options;
  Question({required this.title, required this.options});
}

class Option {
  final String label;
  final String value;
  Option({required this.label, required this.value});
}

class CircadianEvent {
  final String time;
  final String label;
  final IconData icon;
  final Color color;
  CircadianEvent(this.time, this.label, this.icon, this.color);
}
