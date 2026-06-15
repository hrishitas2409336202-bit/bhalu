import 'dart:async';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../theme/app_theme.dart';

class YoutubeWebPlayer extends StatefulWidget {
  final String videoId;
  final double height;
  final bool autoPlay;
  final bool muted;

  const YoutubeWebPlayer({
    super.key,
    required this.videoId,
    this.height = 220,
    this.autoPlay = true,
    this.muted = false,
  });

  @override
  State<YoutubeWebPlayer> createState() => _YoutubeWebPlayerState();
}

class _YoutubeWebPlayerState extends State<YoutubeWebPlayer>
    with TickerProviderStateMixin {
  late YoutubePlayerController _controller;
  bool _isPlaying = false;
  bool _isMuted = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  // Waveform animation
  late List<AnimationController> _waveControllers;
  late List<Animation<double>> _waveAnimations;

  // State stream subscription
  StreamSubscription? _subscription;
  Timer? _positionTimer;

  @override
  void initState() {
    super.initState();
    _isMuted = widget.muted;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: widget.autoPlay,
      params: YoutubePlayerParams(
        mute: _isMuted,
        showControls: false,
        showFullscreenButton: false,
        showVideoAnnotations: false,
      ),
    );

    // Listen to player state stream
    _subscription = _controller.stream.listen((value) {
      if (mounted) {
        final playing = value.playerState == PlayerState.playing;
        setState(() {
          _isPlaying = playing;
          _duration = value.metaData.duration;
        });

        // Control waveform animations based on playback state
        if (playing) {
          for (var c in _waveControllers) {
            if (!c.isAnimating) c.repeat(reverse: true);
          }
        } else {
          for (var c in _waveControllers) {
            c.stop();
          }
        }
      }
    });

    // Poll position via timer (currentTime returns Future<double>, not Stream)
    _positionTimer = Timer.periodic(const Duration(milliseconds: 500), (_) async {
      if (mounted && _isPlaying) {
        try {
          final seconds = await _controller.currentTime;
          if (mounted) {
            setState(() {
              _position = Duration(milliseconds: (seconds * 1000).toInt());
            });
          }
        } catch (_) {}
      }
    });

    // Set up 12 wave bars animations
    _waveControllers = List.generate(
      12,
      (index) => AnimationController(
        duration: Duration(milliseconds: 250 + (index * 60)),
        vsync: this,
      )..repeat(reverse: true),
    );
    _waveAnimations = _waveControllers
        .map((c) => Tween<double>(begin: 0.08, end: 1.0).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOut),
            ))
        .toList();
  }

  @override
  void didUpdateWidget(YoutubeWebPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _controller.loadVideoById(videoId: widget.videoId);
    }
    if (oldWidget.muted != widget.muted) {
      if (widget.muted) {
        _controller.mute();
      } else {
        _controller.unMute();
      }
      setState(() {
        _isMuted = widget.muted;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _positionTimer?.cancel();
    _controller.close();
    for (var c in _waveControllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0D1B2A),
            AppTheme.royalBlue.withOpacity(0.08),
            const Color(0xFF0D1B2A),
          ],
        ),
      ),
      child: Stack(
        children: [
          // The hidden video player (1x1 pixel, offscreen)
          Positioned(
            left: -100,
            top: -100,
            child: SizedBox(
              width: 1,
              height: 1,
              child: YoutubePlayer(
                controller: _controller,
              ),
            ),
          ),

          // Audio visualizer UI
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Wave visualizer bars
                SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(12, (index) {
                      return AnimatedBuilder(
                        animation: _waveAnimations[index],
                        builder: (context, child) {
                          final barHeight = _isPlaying
                              ? 48.0 * _waveAnimations[index].value
                              : 6.0;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 5,
                            height: barHeight.clamp(4.0, 48.0),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppTheme.royalBlue,
                                  AppTheme.brightCyan,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: _isPlaying
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.brightCyan
                                            .withOpacity(0.35),
                                        blurRadius: 6,
                                      )
                                    ]
                                  : [],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                // Status text
                Text(
                  _isPlaying ? '♪  Streaming Audio Only' : '⏸  Playback Paused',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _isPlaying ? AppTheme.brightCyan : AppTheme.textMuted,
                    fontSize: 12,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 12),
                // Progress bar row
                Row(
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: AppTheme.bodySmall
                          .copyWith(fontSize: 10, color: AppTheme.textMuted),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: AppTheme.brightCyan,
                          inactiveTrackColor:
                              AppTheme.cardDarkElevated.withOpacity(0.5),
                          thumbColor: Colors.white,
                          trackHeight: 3,
                          thumbShape:
                              const RoundSliderThumbShape(enabledThumbRadius: 5),
                          overlayShape:
                              const RoundSliderOverlayShape(overlayRadius: 10),
                        ),
                        child: Slider(
                          value: _position.inSeconds.toDouble().clamp(
                                0,
                                _duration.inSeconds > 0
                                    ? _duration.inSeconds.toDouble()
                                    : 100,
                              ),
                          min: 0,
                          max: _duration.inSeconds > 0
                              ? _duration.inSeconds.toDouble()
                              : 100,
                          onChanged: (v) {
                            _controller.seekTo(seconds: v);
                          },
                        ),
                      ),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: AppTheme.bodySmall
                          .copyWith(fontSize: 10, color: AppTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Playback controls row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mute toggle
                    _ControlBtn(
                      icon: _isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: AppTheme.textSecondary,
                      size: 20,
                      onTap: () {
                        if (_isMuted) {
                          _controller.unMute();
                          setState(() => _isMuted = false);
                        } else {
                          _controller.mute();
                          setState(() => _isMuted = true);
                        }
                      },
                    ),
                    const SizedBox(width: 20),
                    // Play/Pause button (main)
                    GestureDetector(
                      onTap: () {
                        if (_isPlaying) {
                          _controller.pauseVideo();
                        } else {
                          _controller.playVideo();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppTheme.glowShadow(AppTheme.royalBlue,
                              blur: 14),
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Loop indicator
                    _ControlBtn(
                      icon: Icons.loop_rounded,
                      color: AppTheme.brightCyan,
                      size: 20,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  const _ControlBtn({
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: size),
      ),
    );
  }
}
