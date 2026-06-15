import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../providers/sleep_provider.dart';
import '../providers/app_state_provider.dart';
import '../widgets/glass_card.dart';
import 'workout_schedule_screen.dart';
import 'chronotype_test_screen.dart';

class AISleepCoachScreen extends StatefulWidget {
  const AISleepCoachScreen({super.key});

  @override
  State<AISleepCoachScreen> createState() => _AISleepCoachScreenState();
}

class _AISleepCoachScreenState extends State<AISleepCoachScreen> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isListening = false;
  late AnimationController _waveController;
  String _listeningText = "";
  String? _attachedImage;

  final List<String> _suggestions = [
    'Why is my deep sleep low?',
    'Explain late caffeine impact',
    'How can I improve my HRV?',
    'Give me a wind-down routine',
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Seed initial message
    _messages.add(ChatMessage(
      text: "Hello! I'm your Ritz Sleep AI Coach. I've analyzed your biometrics from last night (Sleep Score: 78, HRV: 72 ms). What would you like to optimize today?",
      isMe: false,
      timestamp: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _waveController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startVoiceSimulation() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isListening = true;
      _listeningText = "Listening...";
    });
    _waveController.repeat();

    // Staged voice recognition text updates
    Timer(const Duration(milliseconds: 800), () {
      if (mounted && _isListening) {
        setState(() {
          _listeningText = "How can I improve my deep sleep...";
        });
      }
    });

    Timer(const Duration(milliseconds: 1800), () {
      if (mounted && _isListening) {
        setState(() {
          _listeningText = "How can I improve my deep sleep tonight?";
        });
      }
    });

    Timer(const Duration(milliseconds: 2600), () {
      if (mounted && _isListening) {
        final query = _listeningText;
        setState(() {
          _isListening = false;
        });
        _waveController.stop();
        _handleSubmitted(query);
      }
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty && _attachedImage == null) return;
    final String? imgToSend = _attachedImage;
    _textController.clear();
    HapticFeedback.lightImpact();

    setState(() {
      _attachedImage = null; // Clear preview
      _messages.add(ChatMessage(
        text: text,
        isMe: true,
        timestamp: DateTime.now(),
        imagePath: imgToSend,
        isImageMessage: imgToSend != null,
      ));
      _isTyping = true;
    });
    _scrollToBottom();

    final sleepProv = context.read<SleepProvider>();
    final appState = context.read<AppStateProvider>();
    final name = appState.profile.name.isNotEmpty ? appState.profile.name : 'Ritz';
    
    final systemPrompt = "You are a warm, empathetic, and friendly personal sleep coach named Ritz. "
        "You are chatting with $name. Talk like a real human friend who is supportive, encouraging, and easygoing, "
        "rather than a clinical AI robot. Avoid sounding academic, dry, or using rigid lists. "
        "Use friendly conversational transitions (e.g., 'Hey!', 'Ooh, good question!', 'Honestly,', 'Totally get that.'). "
        "Recommend relevant features where helpful, such as 'soundscape mixer' (for Rain/Pink noise), 'circadian rhythm assessment', 'workout schedule', or 'breathing pacer'. "
        "You can refer contextually to these biometrics from last night: "
        "Sleep Score is ${sleepProv.sleepScore}, Resting Heart Rate is ${sleepProv.latestHR?.restingHR ?? 60} bpm, and HRV is 72 ms. "
        "Keep answers concise (max 2-3 sentences), warm, and highly conversational.";

    List<Map<String, String>> requestMessages = [
      {"role": "system", "content": systemPrompt}
    ];

    final lastMessages = _messages.length > 8 ? _messages.sublist(_messages.length - 8) : _messages;
    for (final msg in lastMessages) {
      String msgText = msg.text;
      if (msg.isMe && msg.imagePath != null) {
        msgText = "[Attached: ${msg.imagePath == 'sleep_score_breakdown' ? 'Sleep Score Breakdown Report' : (msg.imagePath == 'hrv_trend' ? 'HRV Recovery Trend' : 'Resting Heart Rate Log')}] $msgText";
      }
      requestMessages.add({
        "role": msg.isMe ? "user" : "assistant",
        "content": msgText,
      });
    }

    // Prepare a placeholder streaming chat message
    final streamingMessage = ChatMessage(
      text: "",
      isMe: false,
      timestamp: DateTime.now(),
      isStreaming: true,
      thinkingSteps: [
        "Initializing secure link to neural model...",
        "Evaluating HRV telemetry (${sleepProv.latestHR?.restingHR ?? 60} bpm baseline)...",
        "Formulating personalized human response..."
      ],
      showThinking: true,
    );

    setState(() {
      _messages.add(streamingMessage);
    });
    _scrollToBottom();

    final client = http.Client();
    try {
      final request = http.Request(
        'POST',
        Uri.parse('https://models.inference.ai.azure.com/chat/completions'),
      );
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer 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',
      });
      request.body = jsonEncode({
        'messages': requestMessages,
        'model': 'gpt-4o-mini',
        'temperature': 0.7,
        'stream': true,
      });

      final response = await client.send(request);

      if (response.statusCode == 200) {
        // Stop global typing indicator spinner once streaming starts
        setState(() {
          _isTyping = false;
        });

        // Hide thinking process steps after a short delay to keep the layout clean
        Timer(const Duration(seconds: 4), () {
          if (mounted) {
            setState(() {
              streamingMessage.showThinking = false;
            });
          }
        });

        final stream = response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter());

        await for (final line in stream) {
          if (line.startsWith('data: ')) {
            final data = line.substring(6).trim();
            if (data == '[DONE]') break;
            try {
              final decoded = jsonDecode(data);
              final content = decoded['choices'][0]['delta']['content'] ?? '';
              if (content.isNotEmpty) {
                if (mounted) {
                  setState(() {
                    streamingMessage.text += content;
                  });
                  _scrollToBottom();
                }
              }
            } catch (_) {}
          }
        }
        
        if (mounted) {
          setState(() {
            streamingMessage.isStreaming = false;
          });
        }
      } else {
        throw Exception("Server status: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error calling AI: $e");
      if (mounted) {
        setState(() {
          _isTyping = false;
          streamingMessage.isStreaming = false;
          streamingMessage.text = "Sorry, I had trouble connecting to my cognitive models. Please check your internet connection and try again!";
        });
        _scrollToBottom();
      }
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sleepProv = context.watch<SleepProvider>();

    return Scaffold(
      backgroundColor: context.background,
      appBar: AppBar(
        title: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.primaryGradient,
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 16),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.background, width: 1.5),
                    boxShadow: AppTheme.glowShadow(Colors.greenAccent, blur: 4),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ritz AI Sleep Coach',
                  style: context.titleMedium.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Times New Roman'),
                ),
                Text(
                  'Active Coach • Bio-telemetry Analyzer',
                  style: context.bodySmall.copyWith(fontSize: 10, color: AppTheme.brightCyan, fontFamily: 'Times New Roman'),
                ),
              ],
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Bio Info bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: context.surface.withOpacity(0.4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _miniMetric('SCORE', '${sleepProv.sleepScore}', AppTheme.royalBlue),
                      _miniMetric('HRV', '72 ms', AppTheme.brightCyan),
                      _miniMetric('RESTING HR', '${sleepProv.latestHR?.restingHR ?? 60} bpm', AppTheme.danger),
                    ],
                  ),
                ),

                // Chat area
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) {
                      final msg = _messages[i];
                      return _buildBubble(msg);
                    },
                  ),
                ),

                if (_isTyping)
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, bottom: 12.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: context.surfaceElevated.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: context.border),
                            ),
                            child: const Row(
                              children: [
                                Text('Ritz is thinking  ', style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                                TypingIndicator(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Suggestions bar
                if (_messages.length <= 2)
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _suggestions.length,
                      itemBuilder: (context, i) {
                        final sug = _suggestions[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ActionChip(
                            label: Text(sug, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Times New Roman')),
                            backgroundColor: context.surface.withOpacity(0.5),
                            labelStyle: TextStyle(color: context.textSecondary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                              side: BorderSide(color: context.border),
                            ),
                            onPressed: () => _handleSubmitted(sug),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 8),

                // Attached Image Preview Bar
                if (_attachedImage != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: context.surfaceElevated.withOpacity(0.95),
                      border: Border(top: BorderSide(color: context.border)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _attachedImage == 'sleep_score_breakdown'
                              ? Icons.nightlight_round
                              : (_attachedImage == 'hrv_trend' ? Icons.favorite_rounded : Icons.speed_rounded),
                          color: _attachedImage == 'sleep_score_breakdown'
                              ? AppTheme.royalBlue
                              : (_attachedImage == 'hrv_trend' ? AppTheme.brightCyan : AppTheme.danger),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _attachedImage == 'sleep_score_breakdown'
                              ? 'Attached: Sleep Score Breakdown.png'
                              : (_attachedImage == 'hrv_trend' ? 'Attached: HRV Recovery Trend.png' : 'Attached: Resting Heart Rate Log.png'),
                          style: context.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setState(() => _attachedImage = null),
                          child: const Icon(Icons.close_rounded, color: Colors.grey, size: 16),
                        ),
                      ],
                    ),
                  ),

                // Input bar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.surface.withOpacity(0.8),
                    border: Border(top: BorderSide(color: context.border)),
                  ),
                  child: Row(
                    children: [
                      // Voice Mode Button
                      GestureDetector(
                        onTap: _startVoiceSimulation,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.surfaceElevated,
                            border: Border.all(color: context.border),
                          ),
                          child: const Icon(Icons.mic_none_rounded, color: AppTheme.brightCyan, size: 20),
                        ),
                      ),
                      // Attach Photo Button
                      GestureDetector(
                        onTap: _showAttachmentOptions,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.surfaceElevated,
                            border: Border.all(color: context.border),
                          ),
                          child: Icon(
                            _attachedImage != null ? Icons.attach_file_rounded : Icons.add_photo_alternate_outlined,
                            color: _attachedImage != null ? AppTheme.success : AppTheme.brightCyan,
                            size: 20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          style: TextStyle(color: context.textPrimary, fontSize: 14, fontFamily: 'Times New Roman'),
                          onSubmitted: _handleSubmitted,
                          decoration: InputDecoration(
                            hintText: 'Ask about deep sleep, HRV, caffeine...',
                            hintStyle: TextStyle(color: context.textMuted, fontSize: 13, fontFamily: 'Times New Roman'),
                            filled: true,
                            fillColor: context.surfaceElevated.withOpacity(0.6),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: context.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: context.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: AppTheme.royalBlue, width: 1.2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _handleSubmitted(_textController.text),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.primaryGradient,
                            boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 8),
                          ),
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Voice simulation overlay
            if (_isListening)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.85),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.mic_rounded, color: AppTheme.brightCyan, size: 64),
                      const SizedBox(height: 24),
                      Text(
                        _listeningText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                      const SizedBox(height: 48),
                      // Animated voice waves
                      SizedBox(
                        width: 250,
                        height: 60,
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: SoundWavePainter(_waveController.value),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Tap anywhere to cancel",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _miniMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelBold.copyWith(fontSize: 8, color: context.textMuted, fontFamily: 'Times New Roman')),
        Text(value, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
      ],
    );
  }

  void _showAttachmentOptions() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDarkElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLg)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Attach Bio-Telemetry Photo', style: AppTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Select a simulated biometric snapshot to analyze:', style: context.bodyMedium),
              const SizedBox(height: 20),
              _buildAttachmentOption(
                title: 'Sleep Score Breakdown',
                subtitle: 'Score: 78, Sleep Debt: 42m',
                icon: Icons.nightlight_round,
                color: AppTheme.royalBlue,
                value: 'sleep_score_breakdown',
              ),
              const SizedBox(height: 12),
              _buildAttachmentOption(
                title: 'HRV Recovery Trend',
                subtitle: 'HRV: 72 ms, Stable recovery',
                icon: Icons.favorite_rounded,
                color: AppTheme.brightCyan,
                value: 'hrv_trend',
              ),
              const SizedBox(height: 12),
              _buildAttachmentOption(
                title: 'Resting Heart Rate Log',
                subtitle: 'RHR: 60 bpm, Strong cardio load',
                icon: Icons.speed_rounded,
                color: AppTheme.danger,
                value: 'resting_hr_log',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttachmentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _attachedImage = value;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Attached $title!'),
            backgroundColor: AppTheme.cardDarkElevated,
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.surface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: context.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.add_rounded, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(ChatMessage message) {
    final isMe = message.isMe;

    final List<Widget> actionButtons = [];
    if (!isMe) {
      final textLower = message.text.toLowerCase();
      if (textLower.contains('breathing') || textLower.contains('breath') || textLower.contains('pacer')) {
        actionButtons.add(_buildActionPill(
          icon: Icons.self_improvement_rounded,
          label: 'Start Breathing Pacer',
          onTap: () {
            context.read<AppStateProvider>().setTabIndex(1);
            Navigator.pop(context);
          },
        ));
      }
      if (textLower.contains('rain') || textLower.contains('noise') || textLower.contains('soundscape') || textLower.contains('mixer')) {
        actionButtons.add(_buildActionPill(
          icon: Icons.music_note_rounded,
          label: 'Open Soundscape Mixer',
          onTap: () {
            context.read<AppStateProvider>().setTabIndex(1);
            Navigator.pop(context);
          },
        ));
      }
      if (textLower.contains('workout') || textLower.contains('exercise') || textLower.contains('schedule') || textLower.contains('calendar')) {
        actionButtons.add(_buildActionPill(
          icon: Icons.fitness_center_rounded,
          label: 'View Workout Calendar',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkoutScheduleScreen()),
            );
          },
        ));
      }
      if (textLower.contains('caffeine') || textLower.contains('coffee') || textLower.contains('water') || textLower.contains('log')) {
        actionButtons.add(_buildActionPill(
          icon: Icons.local_drink_rounded,
          label: 'Log Intake Tracker',
          onTap: () {
            context.read<AppStateProvider>().setTabIndex(0);
            Navigator.pop(context);
          },
        ));
      }
      if (textLower.contains('assessment') || textLower.contains('chronotype') || textLower.contains('circadian') || textLower.contains('rhythm')) {
        actionButtons.add(_buildActionPill(
          icon: Icons.insights_rounded,
          label: 'Circadian Assessment',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChronotypeTestScreen()),
            );
          },
        ));
      }
    }

    // Determine if we should show a bio-telemetry widget inside the chat bubble
    Widget? telemetryWidget;
    final textLower = message.text.toLowerCase();
    if (!isMe) {
      if (textLower.contains('score: 78') || textLower.contains('sleep score')) {
        telemetryWidget = _buildTelemetryCard(
          title: "Sleep Score Analysis",
          value: "78",
          sub: "Fair • Sleep Debt: 42m",
          icon: Icons.nightlight_round,
          progress: 0.78,
          color: AppTheme.royalBlue,
        );
      } else if (textLower.contains('hrv') || textLower.contains('heart rate variability')) {
        telemetryWidget = _buildTelemetryCard(
          title: "Heart Rate Variability",
          value: "72 ms",
          sub: "Balanced • Stable recovery",
          icon: Icons.favorite_rounded,
          progress: 0.72,
          color: AppTheme.brightCyan,
        );
      } else if (textLower.contains('resting hr') || textLower.contains('heart rate') || textLower.contains('bpm')) {
        telemetryWidget = _buildTelemetryCard(
          title: "Resting Heart Rate",
          value: "60 bpm",
          sub: "Excellent cardiovascular load",
          icon: Icons.speed_rounded,
          progress: 0.60,
          color: AppTheme.danger,
        );
      }
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Thinking steps accordion logger
          if (!isMe && message.thinkingSteps != null && message.thinkingSteps!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4.0, bottom: 4.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Material(
                  color: context.surfaceElevated.withOpacity(0.5),
                  child: ExpansionTile(
                    initiallyExpanded: message.showThinking,
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    title: Row(
                      children: [
                        const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(strokeWidth: 1.5, valueColor: AlwaysStoppedAnimation(AppTheme.brightCyan)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Thinking Process...",
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'Courier New',
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                    children: message.thinkingSteps!.map((step) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("> ", style: TextStyle(color: AppTheme.brightCyan, fontFamily: 'Courier New', fontSize: 10)),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontFamily: 'Courier New',
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            decoration: BoxDecoration(
              gradient: isMe
                  ? const LinearGradient(
                      colors: [AppTheme.royalBlue, Color(0xFF1E3C72)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isMe ? null : context.surfaceElevated.withOpacity(0.9),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 16),
              ),
              border: Border.all(
                color: isMe ? AppTheme.royalBlue.withOpacity(0.5) : context.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.isImageMessage && message.imagePath != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          message.imagePath == 'sleep_score_breakdown'
                              ? Icons.nightlight_round
                              : (message.imagePath == 'hrv_trend' ? Icons.favorite_rounded : Icons.speed_rounded),
                          color: message.imagePath == 'sleep_score_breakdown'
                              ? AppTheme.royalBlue
                              : (message.imagePath == 'hrv_trend' ? AppTheme.brightCyan : AppTheme.danger),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.imagePath == 'sleep_score_breakdown'
                                    ? 'Sleep Score Breakdown'
                                    : (message.imagePath == 'hrv_trend' ? 'HRV Recovery Trend' : 'Resting Heart Rate Log'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                              ),
                              const Text('Biometric Snapshot • png', style: TextStyle(color: Colors.grey, fontSize: 8)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (message.text.isEmpty && message.isStreaming)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                  )
                else
                  Text(
                    message.text,
                    style: context.bodyLarge.copyWith(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                if (telemetryWidget != null) ...[
                  const SizedBox(height: 12),
                  telemetryWidget,
                ],
              ],
            ),
          ),
          if (actionButtons.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: actionButtons,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTelemetryCard({
    required String title,
    required String value,
    required String sub,
    required IconData icon,
    required double progress,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  backgroundColor: color.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.bold, fontFamily: 'Times New Roman')),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 9, color: Colors.white54, fontFamily: 'Times New Roman')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPill({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.royalBlue.withOpacity(0.15),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(color: AppTheme.royalBlue.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.brightCyan, size: 12),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  String text;
  final bool isMe;
  final DateTime timestamp;
  final List<String>? thinkingSteps;
  bool showThinking;
  bool isStreaming;
  String? imagePath;
  bool isImageMessage;

  ChatMessage({
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.thinkingSteps,
    this.showThinking = false,
    this.isStreaming = false,
    this.imagePath,
    this.isImageMessage = false,
  });
}

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double delay = index * 0.2;
            final double animValue = (_controller.value - delay) % 1.0;
            final double scale = 1.0 + 0.3 * (1.0 - (animValue - 0.5).abs() * 2).clamp(0.0, 1.0);
            final double opacity = 0.4 + 0.6 * (1.0 - (animValue - 0.5).abs() * 2).clamp(0.0, 1.0);
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.brightCyan.withOpacity(opacity),
              ),
              transform: Matrix4.diagonal3Values(scale, scale, 1.0),
            );
          },
        );
      }),
    );
  }
}

class SoundWavePainter extends CustomPainter {
  final double animationValue;
  SoundWavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.brightCyan.withOpacity(0.7)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final double width = size.width;
    final double height = size.height;
    const int count = 25;
    final double spacing = width / (count - 1);

    for (int i = 0; i < count; i++) {
      final double x = i * spacing;
      final double progress = i / (count - 1);
      final double scale = 1.0 - (2 * progress - 1).abs(); // envelope: max in the middle
      final double waveHeight = math.sin(progress * math.pi * 4 + animationValue * math.pi * 2) * (height / 2) * scale;
      
      canvas.drawLine(
        Offset(x, height / 2 - waveHeight - 2),
        Offset(x, height / 2 + waveHeight + 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SoundWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
