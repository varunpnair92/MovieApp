import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class ChannelModel {
  final String name;
  final String videoId;
  bool isMuted;
  bool isVisible;
  YoutubePlayerController? controller;

  ChannelModel({
    required this.name,
    required this.videoId,
    this.isMuted = true,
    this.isVisible = true,
  });
}
