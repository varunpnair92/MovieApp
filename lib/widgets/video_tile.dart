import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import '../models/channel_model.dart';

class VideoTile extends StatefulWidget {
  final ChannelModel channel;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleFullScreen;
  final bool isFullScreen;

  const VideoTile({
    super.key,
    required this.channel,
    required this.onToggleMute,
    required this.onToggleFullScreen,
    this.isFullScreen = false,
  });

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.channel.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        mute: true,
        showControls: false,
        showFullscreenButton: false,
        loop: true,
      ),
    );
  }

  @override
  void didUpdateWidget(VideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.channel.isMuted) {
      _controller.mute();
    } else {
      _controller.unMute();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.channel.isVisible) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(Icons.visibility_off, color: Colors.white24, size: 40),
        ),
      );
    }

    return PointerInterceptor(
      child: Stack(
        children: [
          YoutubePlayer(
            controller: _controller,
            aspectRatio: 16 / 9,
          ),
          // Gesture detector for mute/unmute
          Positioned.fill(
            child: GestureDetector(
              onTap: widget.onToggleMute,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
          // Channel Label
          Visibility(
            visible: !widget.isFullScreen,
            child: Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.channel.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          // Fullscreen Button
          Visibility(
            visible: !widget.isFullScreen,
            child: Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(
                  Icons.fullscreen,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: widget.onToggleFullScreen,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }
}
