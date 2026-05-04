import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/channel_provider.dart';
import 'widgets/video_tile.dart';
import 'widgets/control_panel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChannelProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live News Grid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF4D4D),
          secondary: Color(0xFF4CAF50),
        ),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isPanelVisible = true;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChannelProvider>(context);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.8),
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.red, blurRadius: 4, spreadRadius: 1),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "LIVE GRID",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 20.0),
              child: Text(
                "${provider.channels.where((c) => c.isVisible).length} CHANNELS ACTIVE",
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
          ),
          IconButton(
            icon: Icon(_isPanelVisible ? Icons.menu_open : Icons.menu),
            onPressed: () => setState(() => _isPanelVisible = !_isPanelVisible),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final visibleChannels = provider.channels.where((c) => c.isVisible).toList();
                final visibleCount = visibleChannels.length;
                final isAnyFullScreen = provider.fullScreenIndex != null;

                return Stack(
                  children: List.generate(provider.channels.length, (index) {
                    final channel = provider.channels[index];
                    final isFullScreen = provider.fullScreenIndex == index;
                    
                    double left = 0;
                    double top = 0;
                    double width = constraints.maxWidth;
                    double height = constraints.maxHeight;

                    bool isHiddenByFullScreen = isAnyFullScreen && !isFullScreen;
                    bool isHiddenByUser = !channel.isVisible;
                    bool isTrulyHidden = isHiddenByFullScreen || isHiddenByUser;

                    if (!isFullScreen) {
                      // Calculate layout based on visible count
                      int crossAxisCount = 1;
                      if (visibleCount > 4) {
                        crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
                      } else if (visibleCount > 1) {
                        crossAxisCount = 2;
                      } else {
                        crossAxisCount = 1;
                      }

                      // Find the index among visible channels
                      int visibleIndex = visibleChannels.indexOf(channel);
                      
                      if (visibleIndex != -1 && !isTrulyHidden) {
                        int row = visibleIndex ~/ crossAxisCount;
                        int col = visibleIndex % crossAxisCount;
                        
                        width = constraints.maxWidth / crossAxisCount;
                        height = width * (9 / 16); 
                        
                        left = col * width;
                        top = row * height;
                      } else {
                        width = 0;
                        height = 0;
                        left = 0;
                        top = 0;
                      }
                    }

                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      left: left,
                      top: top,
                      width: width,
                      height: height,
                      child: Visibility(
                        visible: !isTrulyHidden,
                        maintainState: true,
                        child: VideoTile(
                          key: ValueKey(channel.videoId),
                          channel: channel,
                          onToggleMute: () => provider.toggleMute(index),
                          onToggleFullScreen: () => provider.setFullScreen(isFullScreen ? null : index),
                          isFullScreen: isFullScreen,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          if (_isPanelVisible && provider.fullScreenIndex == null) const ControlPanel(),
        ],
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton(
              onPressed: () => setState(() => _isPanelVisible = !_isPanelVisible),
              child: const Icon(Icons.settings),
            )
          : null,
    );
  }
}
