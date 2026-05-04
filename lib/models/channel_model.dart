class ChannelModel {
  final String name;
  final String videoId;
  bool isMuted;
  bool isVisible;

  ChannelModel({
    required this.name,
    required this.videoId,
    this.isMuted = true,
    this.isVisible = true,
  });
}
