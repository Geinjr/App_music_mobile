import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/my_music_provider.dart';
import '../models/my_song_model.dart';
import '../database/my_db_helper.dart';
import 'now_playing_screen.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<MyMusicProvider>(context, listen: false);
      provider.loadSongs();
      provider.loadTheme();
    });
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MyMusicProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gein Music'),
        actions: [
          IconButton(
            icon: Icon(
              musicProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => musicProvider.toggleTheme(),
          ),
        ],
      ),

      // =========================
      // 🎵 DANH SÁCH BÀI HÁT
      // =========================
      body: musicProvider.songs.isEmpty
          ? const Center(child: Text("Chưa có bài hát nào"))
          : ListView.builder(
              itemCount: musicProvider.songs.length,
              itemBuilder: (context, index) {
                final song = musicProvider.songs[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    onTap: () => musicProvider.playSong(song),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.music_note, size: 30),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(song.artist),
                    trailing: Wrap(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                          ),
                          onPressed: () => _showAddDialog(context, song: song),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => _confirmDelete(context, song.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      // =========================
      // ➕ NÚT THÊM
      // =========================
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),

      // =========================
      // 🎧 MINI PLAYER
      // =========================
      bottomNavigationBar: musicProvider.currentSong == null
          ? null
          : SafeArea(
              child: Container(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 🔥 QUAN TRỌNG
                  children: [
                    // 🔥 THANH TUA
                    Slider(
                      min: 0,
                      max: musicProvider.duration.inSeconds.toDouble() == 0
                          ? 1
                          : musicProvider.duration.inSeconds.toDouble(),
                      value: musicProvider.position.inSeconds
                          .clamp(0, musicProvider.duration.inSeconds)
                          .toDouble(),
                      onChanged: (value) async {
                        final newPosition = Duration(seconds: value.toInt());
                        await context.read<MyMusicProvider>().seek(newPosition);
                      },
                    ),

                    // 🔥 MINI PLAYER
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            transitionDuration: const Duration(
                              milliseconds: 500,
                            ),
                            reverseTransitionDuration: const Duration(
                              milliseconds: 300,
                            ),
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    const NowPlayingScreen(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  const begin = Offset(0, 1);
                                  const end = Offset.zero;
                                  const curve = Curves.easeOutCubic;

                                  var tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: curve));

                                  return SlideTransition(
                                    position: animation.drive(tween),
                                    child: child,
                                  );
                                },
                          ),
                        );
                      },
                      child: ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(musicProvider.currentSong!.title),
                        subtitle: Text(musicProvider.currentSong!.artist),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.skip_previous),
                              onPressed: () => context
                                  .read<MyMusicProvider>()
                                  .previousSong(),
                            ),
                            IconButton(
                              icon: Icon(
                                musicProvider.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                              ),
                              onPressed: () =>
                                  context.read<MyMusicProvider>().togglePlay(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.skip_next),
                              onPressed: () =>
                                  context.read<MyMusicProvider>().nextSong(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // =========================
  // 📥 FORM THÊM / SỬA
  // =========================

  void _showAddDialog(BuildContext context, {MySong? song}) {
    final titleController = TextEditingController(text: song?.title ?? "");
    final artistController = TextEditingController(text: song?.artist ?? "");
    final urlController = TextEditingController(text: song?.url ?? "");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(song == null ? "Thêm bài hát" : "Chỉnh sửa bài hát"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Tên bài hát"),
                ),
                TextField(
                  controller: artistController,
                  decoration: const InputDecoration(labelText: "Ca sĩ"),
                ),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(labelText: "Link MP3"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Hủy"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Lưu"),
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    artistController.text.isEmpty ||
                    urlController.text.isEmpty) {
                  return;
                }

                if (song == null) {
                  // 🔥 Thêm mới bằng Provider
                  await context.read<MyMusicProvider>().addSong(
                    titleController.text,
                    artistController.text,
                    urlController.text,
                  );
                } else {
                  // 🔥 Cập nhật bằng Provider
                  await context.read<MyMusicProvider>().updateSong(
                    song.id!,
                    titleController.text,
                    artistController.text,
                    urlController.text,
                  );
                }

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  // =========================
  // ❌ XÁC NHẬN XÓA
  // =========================
  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () {
              context.read<MyMusicProvider>().deleteSong(id);
              Navigator.pop(context);
            },
            child: const Text('Có', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
