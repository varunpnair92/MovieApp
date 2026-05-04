import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart' as iframe;
import 'package:youtube_player_flutter/youtube_player_flutter.dart' as mobile;
import '../models/channel_model.dart';

class ChannelProvider with ChangeNotifier {
  final List<ChannelModel> _channels = [
    ChannelModel(name: "24 News", videoId: "1wECsnGZcfc"),
    ChannelModel(name: "Asianet News", videoId: "s0LLVQeMmtU"),
    ChannelModel(name: "Reporter TV", videoId: "nObUcHKZEGY"),
    ChannelModel(name: "Big TV", videoId: "AT0fo8Ty4jo"),
    ChannelModel(name: "Manorama News", videoId: "tgBTspqA5nY"),
    ChannelModel(name: "Mathrubhumi News", videoId: "YGEgelAiUf0"),
    ChannelModel(name: "Janam TV", videoId: "T9Ol2JHqKlM"),
    ChannelModel(name: "MediaOne TV", videoId: "-8d8-c0yvyU"),
    ChannelModel(name: "Kairali News", videoId: "yiiqRHY1Bl8"),
  ];

  int? _fullScreenIndex;

  ChannelProvider() {
    _initControllers();
  }

  void _initControllers() {
    for (var channel in _channels) {
      if (kIsWeb) {
        channel.controller = iframe.YoutubePlayerController.fromVideoId(
          videoId: channel.videoId,
          autoPlay: true,
          params: const iframe.YoutubePlayerParams(
            mute: true,
            showControls: false,
            showFullscreenButton: false,
            loop: true,
            playsInline: true,
          ),
        );
      } else {
        channel.controller = mobile.YoutubePlayerController(
          initialVideoId: channel.videoId,
          flags: const mobile.YoutubePlayerFlags(
            autoPlay: true,
            mute: true,
            disableDragSeek: true,
            loop: true,
            isLive: true,
            forceHD: false,
            enableCaption: false,
          ),
        );
      }
    }
  }

  List<ChannelModel> get channels => _channels;
  int? get fullScreenIndex => _fullScreenIndex;

  void setFullScreen(int? index) {
    _fullScreenIndex = index;
    notifyListeners();
  }

  void toggleMute(int index) {
    bool wasMuted = _channels[index].isMuted;
    
    // Audio Focus: Mute all first
    for (var channel in _channels) {
      channel.isMuted = true;
      if (channel.controller != null) {
        if (kIsWeb) {
          (channel.controller as iframe.YoutubePlayerController).mute();
        } else {
          (channel.controller as mobile.YoutubePlayerController).mute();
        }
      }
    }

    // Toggle target
    _channels[index].isMuted = !wasMuted;
    if (_channels[index].isMuted) {
      if (kIsWeb) {
        (_channels[index].controller as iframe.YoutubePlayerController).mute();
      } else {
        (_channels[index].controller as mobile.YoutubePlayerController).mute();
      }
    } else {
      if (kIsWeb) {
        (_channels[index].controller as iframe.YoutubePlayerController).unMute();
      } else {
        (_channels[index].controller as mobile.YoutubePlayerController).unMute();
      }
    }
    notifyListeners();
  }

  void toggleVisibility(int index) {
    _channels[index].isVisible = !_channels[index].isVisible;
    notifyListeners();
  }

  void muteAll() {
    for (var channel in _channels) {
      channel.isMuted = true;
      if (channel.controller != null) {
        if (kIsWeb) {
          (channel.controller as iframe.YoutubePlayerController).mute();
        } else {
          (channel.controller as mobile.YoutubePlayerController).mute();
        }
      }
    }
    notifyListeners();
  }

  void unmuteAll() {
    for (var channel in _channels) {
      channel.isMuted = false;
      if (channel.controller != null) {
        if (kIsWeb) {
          (channel.controller as iframe.YoutubePlayerController).unMute();
        } else {
          (channel.controller as mobile.YoutubePlayerController).unMute();
        }
      }
    }
    notifyListeners();
  }

  void showAll() {
    for (var channel in _channels) {
      channel.isVisible = true;
    }
    notifyListeners();
  }

  void hideAll() {
    for (var channel in _channels) {
      channel.isVisible = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (var channel in _channels) {
      if (channel.controller != null) {
        if (kIsWeb) {
          (channel.controller as iframe.YoutubePlayerController).close();
        } else {
          (channel.controller as mobile.YoutubePlayerController).dispose();
        }
      }
    }
    super.dispose();
  }
}
