import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LyricsWidget extends StatefulWidget {
  final String songTitle;

  const LyricsWidget({super.key, required this.songTitle});

  @override
  State<LyricsWidget> createState() => _LyricsWidgetState();
}

class _LyricsWidgetState extends State<LyricsWidget> {
  String lyrics = "Loading lyrics...";
  bool fileExists = false;

  @override
  void initState() {
    super.initState();
    loadLyrics();
  }

  // Hàm chuẩn hóa tên file từ songTitle
  String normalizeFileName(String title) {
    String fileName = title
        .trim()
        .toLowerCase(); // xóa khoảng trắng đầu/cuối + chữ thường
    fileName = fileName.replaceAll(' ', '_'); // space → _
    fileName = fileName.replaceAll(
      RegExp(r'[\/\\\:\*\?\"\<\>\|]'),
      '',
    ); // loại ký tự đặc biệt
    fileName = fileName.replaceAll(
      RegExp(r'_+$'),
      '',
    ); // loại bỏ _ dư thừa cuối
    fileName = fileName.replaceAll(RegExp(r'^_+'), ''); // loại bỏ _ dư thừa đầu
    return '$fileName.txt';
  }

  Future<void> loadLyrics() async {
    final fileName = normalizeFileName(widget.songTitle);

    try {
      debugPrint("App đang tìm file lyrics: $fileName");
      final text = await rootBundle.loadString('assets/lyrics/$fileName');
      debugPrint("✅ Load thành công: $fileName (${text.length} ký tự)");
      setState(() {
        lyrics = text;
        fileExists = true;
      });
    } catch (e) {
      debugPrint("❌ Lỗi load lyrics: $fileName → $e");
      setState(() {
        lyrics = "No lyrics available";
        fileExists = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Text(
        lyrics,
        style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.6),
      ),
    );
  }
}
