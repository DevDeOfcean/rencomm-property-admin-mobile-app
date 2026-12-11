import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

bool isVideoMedia(String source) {
  final path = Uri.tryParse(source)?.path.toLowerCase() ?? source.toLowerCase();
  return const {
    '.avi',
    '.m4v',
    '.mkv',
    '.mov',
    '.mp4',
    '.mpeg',
    '.mpg',
    '.webm',
  }.any(path.endsWith);
}

class PropertyMediaThumbnail extends StatelessWidget {
  final String source;
  final bool isLocalFile;

  const PropertyMediaThumbnail({
    super.key,
    required this.source,
    this.isLocalFile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isVideoMedia(source)) {
      return Container(
        color: const Color(0xFF1F2937),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.videocam_outlined, color: Colors.white54, size: 38),
            Icon(Icons.play_circle_fill, color: Colors.white, size: 28),
          ],
        ),
      );
    }

    return isLocalFile
        ? Image.file(
            File(source),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _brokenMedia(),
          )
        : Image.network(
            source,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _brokenMedia(),
          );
  }

  Widget _brokenMedia() => Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
      );
}

class PropertyVideoPlayer extends StatefulWidget {
  final String source;
  final bool isLocalFile;

  const PropertyVideoPlayer({
    super.key,
    required this.source,
    this.isLocalFile = false,
  });

  @override
  State<PropertyVideoPlayer> createState() => _PropertyVideoPlayerState();
}

class _PropertyVideoPlayerState extends State<PropertyVideoPlayer> {
  late final VideoPlayerController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = widget.isLocalFile
        ? VideoPlayerController.file(File(widget.source))
        : VideoPlayerController.networkUrl(Uri.parse(widget.source));
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(false);
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Unable to play this video: $error');
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (!_controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final aspectRatio = _controller.value.aspectRatio > 0
        ? _controller.value.aspectRatio
        : 16 / 9;
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller,
              builder: (context, value, child) => IconButton(
                onPressed: () =>
                    value.isPlaying ? _controller.pause() : _controller.play(),
                icon: Icon(
                  value.isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: Colors.white,
                  size: 56,
                ),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 4,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Colors.blue,
                  bufferedColor: Colors.white54,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
