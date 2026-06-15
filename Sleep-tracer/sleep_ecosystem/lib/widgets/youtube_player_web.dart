// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';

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

class _YoutubeWebPlayerState extends State<YoutubeWebPlayer> {
  late String _viewId;

  @override
  void initState() {
    super.initState();
    _viewId = 'yt-player-${widget.videoId}-${DateTime.now().millisecondsSinceEpoch}';
    _registerView();
  }

  void _registerView() {
    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(_viewId, (int viewId) {
      final iframe = html.IFrameElement()
        ..width = '100%'
        ..height = '100%'
        ..src = _buildEmbedUrl()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.position = 'absolute'
        ..style.top = '0'
        ..style.left = '0'
        ..allowFullscreen = true
        ..setAttribute('allow', 'autoplay; encrypted-media; picture-in-picture');
      return iframe;
    });
  }

  String _buildEmbedUrl() {
    final params = [
      'autoplay=${widget.autoPlay ? 1 : 0}',
      'mute=${widget.muted ? 1 : 0}',
      'loop=1',
      'playlist=${widget.videoId}',
      'controls=1',
      'rel=0',
      'modestbranding=1',
      'enablejsapi=1',
    ].join('&');
    return 'https://www.youtube.com/embed/${widget.videoId}?$params';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: HtmlElementView(viewType: _viewId),
          ),
        ],
      ),
    );
  }
}
