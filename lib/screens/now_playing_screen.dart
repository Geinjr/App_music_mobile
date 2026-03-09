import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/my_music_provider.dart';
import '../widgets/lyrics_widget.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _showLyrics = false;

  Color _backgroundColor = Colors.deepPurple;

  Color _generateColor(String text) {
    final hash = text.hashCode;
    final r = (hash & 0xFF0000) >> 16;
    final g = (hash & 0x00FF00) >> 8;
    final b = (hash & 0x0000FF);
    return Color.fromARGB(
      255,
      100 + (r % 156),
      100 + (g % 156),
      100 + (b % 156),
    );
  }

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyMusicProvider>();
    final song = provider.currentSong;
    if (song == null) return const Scaffold();

    _backgroundColor = _generateColor(song.title);

    if (provider.isPlaying) {
      if (!_rotationController.isAnimating) _rotationController.repeat();
    } else {
      _rotationController.stop();
    }

    final double screenWidth = MediaQuery.of(context).size.width;
    final double discMaxHeight = screenWidth * 0.75;
    final double discMinHeight = screenWidth * 0.55;
    final double lyricsHeight = _showLyrics ? 300 : 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Gradient background phủ toàn màn hình
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.5, 1.0],
                  colors: [
                    _backgroundColor.withOpacity(0.9),
                    _backgroundColor.withOpacity(0.6),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),

          // Blur layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),

          // Nội dung
          LayoutBuilder(
            builder: (context, constraints) {
              final maxHeight = constraints.maxHeight;

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),

                        // Disc với animation resize + glow effect
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                          height: _showLyrics ? discMinHeight : discMaxHeight,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Glow effect phía sau disc
                              if (provider.isPlaying)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 500),
                                  width: _showLyrics
                                      ? discMinHeight * 1.3
                                      : discMaxHeight * 1.3,
                                  height: _showLyrics
                                      ? discMinHeight * 1.3
                                      : discMaxHeight * 1.3,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _backgroundColor.withOpacity(
                                          0.5,
                                        ),
                                        blurRadius: 50,
                                        spreadRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),

                              // Disc quay
                              AnimatedBuilder(
                                animation: _rotationController,
                                builder: (context, child) {
                                  return Transform.rotate(
                                    angle: _rotationController.value * 6.3,
                                    child: child,
                                  );
                                },
                                child: _buildDisc(song.title),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Song info
                        _buildSongInfo(song),

                        const SizedBox(height: 20),

                        // Slider
                        _buildSlider(provider),

                        const SizedBox(height: 20),

                        // Nút LYRICS
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _showLyrics = !_showLyrics;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _showLyrics ? "HIDE LYRICS" : "LYRICS",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.skip_previous,
                                size: 45,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                provider.previousSong();
                                setState(() {
                                  _showLyrics = false; // reset lyrics
                                });
                              },
                            ),
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: Icon(
                                  provider.isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  size: 40,
                                  color: Colors.black,
                                ),
                                onPressed: () => provider.togglePlay(),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.skip_next,
                                size: 45,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                provider.nextSong();
                                setState(() {
                                  _showLyrics = false; // reset lyrics
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Lyrics với animation fade + slide, rebuild khi bài mới
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity: _showLyrics ? 1.0 : 0.0,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            height: lyricsHeight,
                            child: SingleChildScrollView(
                              child: LyricsWidget(
                                key: ValueKey(song.title),
                                songTitle: song.title,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== WIDGETS ====================

  Widget _buildDisc(String title) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _generateColor(title).withOpacity(0.6),
            blurRadius: 60,
            spreadRadius: 10,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: Image.asset('assets/images/vinyl.png', fit: BoxFit.cover),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white.withOpacity(0.15), Colors.transparent],
                radius: 0.8,
                center: const Alignment(-0.3, -0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongInfo(song) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          song.title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          song.artist,
          style: const TextStyle(fontSize: 18, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildSlider(provider) {
    return Column(
      children: [
        Slider(
          activeColor: Colors.white,
          inactiveColor: Colors.white24,
          min: 0,
          max: provider.duration.inSeconds == 0
              ? 1
              : provider.duration.inSeconds.toDouble(),
          value: provider.position.inSeconds
              .clamp(0, provider.duration.inSeconds)
              .toDouble(),
          onChanged: (value) {
            provider.seek(Duration(seconds: value.toInt()));
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTime(provider.position),
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                _formatTime(provider.duration),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
