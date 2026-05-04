import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import '../providers/channel_provider.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChannelProvider>(context);

    return PointerInterceptor(
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A).withOpacity(0.8),
          border: const Border(left: BorderSide(color: Colors.white10)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "AUDIO FOCUS",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility, size: 18, color: Colors.white54),
                        onPressed: provider.showAll,
                        tooltip: "Show All",
                      ),
                      IconButton(
                        icon: const Icon(Icons.visibility_off, size: 18, color: Colors.white54),
                        onPressed: provider.hideAll,
                        tooltip: "Hide All",
                      ),
                    ],
                  )
                ],
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: provider.channels.length,
                itemBuilder: (context, index) {
                  final channel = provider.channels[index];
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.white10,
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(fontSize: 10, color: Colors.white70),
                      ),
                    ),
                    title: Text(
                      channel.name,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            channel.isMuted ? Icons.volume_off : Icons.volume_up,
                            color: channel.isMuted ? Colors.white24 : Colors.redAccent,
                            size: 20,
                          ),
                          onPressed: () => provider.toggleMute(index),
                        ),
                        IconButton(
                          icon: Icon(
                            provider.fullScreenIndex == index ? Icons.fullscreen_exit : Icons.fullscreen,
                            color: provider.fullScreenIndex == index ? Colors.redAccent : Colors.white70,
                            size: 20,
                          ),
                          onPressed: () => provider.setFullScreen(provider.fullScreenIndex == index ? null : index),
                        ),
                        IconButton(
                          icon: Icon(
                            channel.isVisible ? Icons.remove_red_eye : Icons.visibility_off,
                            color: channel.isVisible ? Colors.white70 : Colors.white24,
                            size: 20,
                          ),
                          onPressed: () => provider.toggleVisibility(index),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: provider.muteAll,
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white70),
                      child: const Text("Mute All"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: provider.unmuteAll,
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white70),
                      child: const Text("Unmute All"),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
