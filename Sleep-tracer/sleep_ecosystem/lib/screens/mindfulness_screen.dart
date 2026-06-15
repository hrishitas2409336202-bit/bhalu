import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/sleep_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/breathing_pacer.dart';
import '../widgets/youtube_web_player.dart';
import '../services/youtube_service.dart';

/// Wind Down Screen — Evening Routine with YouTube-powered music player.
class MindfulnessScreen extends StatefulWidget {
  const MindfulnessScreen({super.key});

  @override
  State<MindfulnessScreen> createState() => _MindfulnessScreenState();
}

class _MindfulnessScreenState extends State<MindfulnessScreen>
    with TickerProviderStateMixin {
  bool _hydrationDone = false;
  bool _breathingDone = false;
  bool _autoFade = true;
  bool _sleepModeActive = false;
  bool _isSearching = false;
  bool _playerMuted = false;
  Timer? _sleepTimer;
  Duration _sleepElapsed = Duration.zero;
  String _liveTimeStr = '';

  static const List<_TrackInfo> _trackList = [
    _TrackInfo(name: 'Deep Space Ambient', icon: Icons.stars_rounded, color: AppTheme.royalBlue),
    _TrackInfo(name: 'Pacific Coast Surf', icon: Icons.waves_rounded, color: AppTheme.brightCyan),
    _TrackInfo(name: 'Whispering Pines', icon: Icons.forest_rounded, color: AppTheme.success),
    _TrackInfo(name: 'Pink Noise', icon: Icons.graphic_eq_rounded, color: AppTheme.purple),
    _TrackInfo(name: 'Tibetan Singing Bowls', icon: Icons.radio_button_checked_rounded, color: AppTheme.amber),
    _TrackInfo(name: 'Guided Sleep Meditation', icon: Icons.self_improvement_rounded, color: AppTheme.pink),
  ];

  int _selectedTrackIndex = 0;
  String? _currentVideoId;
  String? _currentVideoTitle;
  List<YoutubeTrack> _searchResults = [];
  String? _searchError;

  // Key to force rebuild YouTube player widget on video change
  Key _playerKey = const ValueKey('init');

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    // Load first track on start
    _searchAndPlay(_trackList[0].name, 0);
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startSleepTracking(SleepProvider sleepProv) {
    sleepProv.startSleepSession();
    _sleepElapsed = Duration.zero;
    _updateLiveTime();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (sleepProv.sleepStartTime != null) {
            _sleepElapsed = DateTime.now().difference(sleepProv.sleepStartTime!);
          }
          _updateLiveTime();
        });
      }
    });
  }

  void _updateLiveTime() {
    final now = DateTime.now();
    final hour = now.hour == 0 ? 12 : (now.hour > 12 ? now.hour - 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    _liveTimeStr = '$hour:$minute:$second $ampm';
  }

  void _stopSleepTracking(SleepProvider sleepProv) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepProv.endSleepSession();
  }

  Widget _buildSleepModeOverlay(BuildContext context, SleepProvider sleepProv) {
    final elapsedSecs = _sleepElapsed.inSeconds;
    final hrs = (elapsedSecs ~/ 3600).toString().padLeft(2, '0');
    final mins = ((elapsedSecs % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (elapsedSecs % 60).toString().padLeft(2, '0');

    return PopScope(
      canPop: false,
      child: Container(
        color: Colors.black.withOpacity(0.95),
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.royalBlue.withOpacity(0.15),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.royalBlue.withOpacity(0.3 * _pulseAnimation.value),
                            blurRadius: 40,
                            spreadRadius: 10,
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.nights_stay_rounded,
                        color: AppTheme.royalBlue,
                        size: 64,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 48),
              Text(
                'Sleep Session Active',
                style: context.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your device is now in sleep mode.',
                style: context.bodyMedium.copyWith(
                  color: AppTheme.textMuted,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const Spacer(),
              Text(
                _liveTimeStr,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Time Asleep: $hrs:$mins:$secs',
                style: TextStyle(
                  fontSize: 20,
                  color: AppTheme.brightCyan.withOpacity(0.85),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.royalBlue, AppTheme.brightCyan],
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 15),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _sleepModeActive = false;
                          _playerMuted = false;
                        });
                        _stopSleepTracking(sleepProv);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                      ),
                      icon: const Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 22),
                      label: const Text(
                        'Wake Up & Log Sleep',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _searchAndPlay(String query, int trackIndex) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
      _currentVideoId = null;
    });

    final results = await YoutubeService.search(query);

    if (!mounted) return;

    if (results.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchError = 'No results found. Check internet connection or API quota.';
      });
      return;
    }

    setState(() {
      _searchResults = results;
      _isSearching = false;
      _selectedTrackIndex = trackIndex;
    });

    _loadVideo(results.first.videoId, results.first.title);
  }

  void _loadVideo(String videoId, String title) {
    setState(() {
      _currentVideoId = videoId;
      _currentVideoTitle = title;
      _playerKey = ValueKey('yt-$videoId-${DateTime.now().millisecondsSinceEpoch}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final sleepProv = context.watch<SleepProvider>();
    final currentTrack = _trackList[_selectedTrackIndex];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── HEADER ─────────────────────────────────────────
              Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: const Icon(Icons.nightlight_round, color: Colors.white, size: 14),
                  ),
                  const SizedBox(width: 8),
                  Text('Ritz Sleep', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Icon(Icons.settings_outlined, size: 20, color: AppTheme.textMuted),
                ],
              ),
              const SizedBox(height: 20),

              Text('Evening Routine', style: AppTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Prepare your mind and body for restorative rest.', style: AppTheme.bodyMedium),
              const SizedBox(height: 24),

              // ─── RITUALS ─────────────────────────────────────────
              Text('RITUALS', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    _RitualRow(
                      icon: Icons.water_drop_rounded,
                      iconColor: AppTheme.brightCyan,
                      title: 'Hydration',
                      subtitle: 'Drink 250ml of water',
                      isDone: _hydrationDone,
                      onTap: () {
                        setState(() => _hydrationDone = !_hydrationDone);
                        sleepProv.logWaterIntake(250);
                      },
                    ),
                    const Divider(color: AppTheme.glassBorder, height: 1),
                    _RitualRow(
                      icon: Icons.air_rounded,
                      iconColor: AppTheme.purple,
                      title: 'Deep Breathing',
                      subtitle: 'Box breath — 4-7-8 technique',
                      isDone: _breathingDone,
                      onTap: () => setState(() => _breathingDone = !_breathingDone),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── SLEEP MUSIC (YOUTUBE) ───────────────────────────
              Row(
                children: [
                  Text('SLEEP MUSIC', style: AppTheme.labelBold),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.play_circle_filled_rounded, color: Colors.red, size: 12),
                        const SizedBox(width: 4),
                        Text('YouTube', style: AppTheme.labelBold.copyWith(color: Colors.red, fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Tap a category to search & play real YouTube music', style: AppTheme.bodySmall),
              const SizedBox(height: 12),

              // Track selector grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.25,
                children: List.generate(_trackList.length, (index) {
                  final track = _trackList[index];
                  final isSelected = _selectedTrackIndex == index;
                  return GestureDetector(
                    onTap: () {
                      if (!_isSearching && _selectedTrackIndex != index) {
                        _searchAndPlay(track.name, index);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? track.color.withOpacity(0.14)
                            : AppTheme.cardDark.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: isSelected ? track.color.withOpacity(0.55) : AppTheme.glassBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: isSelected ? AppTheme.glowShadow(track.color, blur: 12) : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected && _isSearching)
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: track.color),
                            )
                          else
                            Icon(track.icon, color: isSelected ? track.color : AppTheme.textMuted, size: 22),
                          const SizedBox(height: 5),
                          Text(
                            track.name,
                            style: AppTheme.bodySmall.copyWith(
                              color: isSelected ? track.color : AppTheme.textMuted,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 9,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              // ─── YOUTUBE PLAYER CARD ─────────────────────────────
              GlassCard(
                glowColor: currentTrack.color,
                padding: const EdgeInsets.all(0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: Row(
                        children: [
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (_, child) => Opacity(
                              opacity: (_currentVideoId != null && !_isSearching)
                                  ? _pulseAnimation.value
                                  : 0.3,
                              child: child,
                            ),
                            child: Icon(Icons.music_note_rounded, color: currentTrack.color, size: 18),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('NOW PLAYING',
                                    style: AppTheme.labelBold.copyWith(color: currentTrack.color, fontSize: 9)),
                                Text(
                                  _isSearching
                                      ? 'Searching YouTube for "${currentTrack.name}"...'
                                      : (_currentVideoTitle ?? currentTrack.name),
                                  style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Error banner
                    if (_searchError != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.danger.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppTheme.danger, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_searchError!,
                                    style: AppTheme.bodySmall.copyWith(color: AppTheme.danger)),
                              ),
                              GestureDetector(
                                onTap: () => _searchAndPlay(currentTrack.name, _selectedTrackIndex),
                                child: Text('Retry',
                                    style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.royalBlue, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Loading state
                    if (_isSearching)
                      Container(
                        height: 180,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: CircularProgressIndicator(color: currentTrack.color, strokeWidth: 3),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Searching YouTube...',
                              style: AppTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),

                    // YouTube iframe player
                    if (!_isSearching && _currentVideoId != null && _searchError == null)
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(AppTheme.radiusMd),
                          bottomRight: Radius.circular(AppTheme.radiusMd),
                        ),
                        child: YoutubeWebPlayer(
                          key: _playerKey,
                          videoId: _currentVideoId!,
                          height: 220,
                          autoPlay: true,
                          muted: _playerMuted,
                        ),
                      ),

                    // Search results list
                    if (_searchResults.isNotEmpty && !_isSearching && _searchError == null) ...[
                      const Divider(color: AppTheme.glassBorder, height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Row(
                          children: [
                            Text('MORE RESULTS', style: AppTheme.labelBold.copyWith(fontSize: 9)),
                            const Spacer(),
                            Text('tap any to play',
                                style: AppTheme.bodySmall.copyWith(fontSize: 9, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      ..._searchResults.map((track) {
                        final isActive = track.videoId == _currentVideoId;
                        return GestureDetector(
                          onTap: () => _loadVideo(track.videoId, track.title),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? currentTrack.color.withOpacity(0.1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              border: Border.all(
                                color: isActive ? currentTrack.color.withOpacity(0.3) : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Thumbnail
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: track.thumbnailUrl.isNotEmpty
                                      ? Image.network(
                                          track.thumbnailUrl,
                                          width: 52,
                                          height: 38,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _thumbPlaceholder(currentTrack.color),
                                        )
                                      : _thumbPlaceholder(currentTrack.color),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        track.title,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: isActive ? currentTrack.color : AppTheme.textPrimary,
                                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                          fontSize: 11,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        track.channelTitle,
                                        style: AppTheme.bodySmall.copyWith(fontSize: 9, color: AppTheme.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                isActive
                                    ? Icon(Icons.equalizer_rounded, color: currentTrack.color, size: 18)
                                     : Icon(Icons.play_circle_outline_rounded, color: AppTheme.textMuted, size: 18),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── AUTO FADE TOGGLE ────────────────────────────────
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.brightCyan.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.brightCyan, size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Auto-Fade on Sleep Detection',
                              style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('Gradually lower volume as you drift off', style: AppTheme.bodySmall),
                        ],
                      ),
                    ),
                    Switch(
                      value: _autoFade,
                      activeColor: AppTheme.brightCyan,
                      activeTrackColor: AppTheme.brightCyan.withOpacity(0.3),
                      inactiveTrackColor: AppTheme.cardDark,
                      onChanged: (v) => setState(() => _autoFade = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── BREATHING PACER ─────────────────────────────────
              Text('BREATHING PACER', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                glowColor: AppTheme.brightCyan,
                child: const Center(child: BreathingPacer()),
              ),
              const SizedBox(height: 24),

              // ─── ENTER SLEEP MODE BUTTON ─────────────────────────
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _sleepModeActive
                        ? const LinearGradient(colors: [Color(0xFF1A2332), Color(0xFF1A2332)])
                        : AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    border: _sleepModeActive
                        ? Border.all(color: AppTheme.royalBlue.withOpacity(0.5))
                        : null,
                    boxShadow: _sleepModeActive ? [] : AppTheme.glowShadow(AppTheme.royalBlue, blur: 20),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _sleepModeActive = !_sleepModeActive;
                        _playerMuted = _sleepModeActive;
                      });
                      if (_sleepModeActive) {
                        _startSleepTracking(sleepProv);
                      } else {
                        _stopSleepTracking(sleepProv);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(_sleepModeActive
                            ? 'Sleep mode activated — audio muted 🌙'
                            : 'Sleep mode deactivated'),
                        backgroundColor: AppTheme.cardDarkElevated,
                        duration: const Duration(seconds: 2),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
                    ),
                    icon: Icon(
                      _sleepModeActive ? Icons.wb_sunny_rounded : Icons.bedtime_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: Text(
                      _sleepModeActive ? 'Wake Up Mode' : 'Enter Sleep Mode',
                      style: const TextStyle(
                          fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
          if (_sleepModeActive)
            _buildSleepModeOverlay(context, sleepProv),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder(Color color) {
    return Container(
      width: 52,
      height: 38,
      color: AppTheme.cardDark,
      child: Icon(Icons.music_note_rounded, size: 18, color: color),
    );
  }
}

class _TrackInfo {
  final String name;
  final IconData icon;
  final Color color;
  const _TrackInfo({required this.name, required this.icon, required this.color});
}

class _RitualRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isDone;
  final VoidCallback onTap;

  const _RitualRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: AppTheme.bodySmall),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppTheme.success.withOpacity(0.15) : Colors.transparent,
                border: Border.all(
                  color: isDone ? AppTheme.success : AppTheme.glassBorder,
                  width: 1.5,
                ),
              ),
              child: isDone ? const Icon(Icons.check_rounded, color: AppTheme.success, size: 16) : null,
            ),
          ),
        ],
      ),
    );
  }
}
