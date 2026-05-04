import 'package:flutter/material.dart';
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
    }

    // Toggle target
    _channels[index].isMuted = !wasMuted;
    notifyListeners();
  }

  void toggleVisibility(int index) {
    _channels[index].isVisible = !_channels[index].isVisible;
    notifyListeners();
  }

  void muteAll() {
    for (var channel in _channels) {
      channel.isMuted = true;
    }
    notifyListeners();
  }

  void unmuteAll() {
    for (var channel in _channels) {
      channel.isMuted = false;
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
}
