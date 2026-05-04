import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart' as iframe;
import 'package:youtube_player_flutter/youtube_player_flutter.dart' as mobile;
import 'package:pointer_interceptor/pointer_interceptor.dart';
import '../models/channel_model.dart';

class VideoTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (!channel.isVisible) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(Icons.visibility_off, color: Colors.white24, size: 40),
        ),
      );
    }

    // Ensure we have a controller
    final controller = channel.controller;
    if (controller == null) return const SizedBox.shrink();

    return Stack(
      children: [
        // The Video Player (underneath)
        if (kIsWeb)
          iframe.YoutubePlayer(
            controller: controller as iframe.YoutubePlayerController,
            aspectRatio: 16 / 9,
          )
        else
          mobile.YoutubePlayer(
            controller: controller as mobile.YoutubePlayerController,
            aspectRatio: 16 / 9,
            showVideoProgressIndicator: false,
          ),
        
        // The Gesture Interceptor (on top)
        Positioned.fill(
          child: PointerInterceptor(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleMute,
              onDoubleTap: onToggleFullScreen,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
        ),
        
        // Channel Label
        if (!isFullScreen)
          Positioned(
            top: 8,
            left: 8,
            child: PointerInterceptor(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  channel.name,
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
        if (!isFullScreen)
          Positioned(
            top: 4,
            right: 4,
            child: PointerInterceptor(
              child: IconButton(
                icon: const Icon(
                  Icons.fullscreen,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: onToggleFullScreen,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
      ],
    );
  }
}
