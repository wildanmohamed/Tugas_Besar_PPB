import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../services/navigation_service.dart';
import '../theme/colors.dart';

/// Pemutar video YouTube (embed resmi) + tombol cadangan "Buka di YouTube".
class NewsVideo extends StatefulWidget {
  final String videoId;
  final String source;

  const NewsVideo({super.key, required this.videoId, this.source = ''});

  @override
  State<NewsVideo> createState() => _NewsVideoState();
}

class _NewsVideoState extends State<NewsVideo> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source.isEmpty ? 'YouTube' : widget.source;
    return Column(
      children: [
        YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
        Container(
          color: context.appSurface,
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          child: Row(
            children: [
              Icon(Icons.play_circle_outline, color: context.appAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Video: $source (YouTube)',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
              TextButton.icon(
                onPressed: () => openExternal(
                  context,
                  'https://www.youtube.com/watch?v=${widget.videoId}',
                ),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Buka di YouTube'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
