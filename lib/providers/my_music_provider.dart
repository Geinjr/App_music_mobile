import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';

import '../database/my_db_helper.dart';
import '../models/my_song_model.dart';

class MyMusicProvider with ChangeNotifier {
  final MyDatabaseHelper _dbHelper = MyDatabaseHelper();

  // =========================
  // 🎵 AUDIO PLAYER
  // =========================
  final AudioPlayer _audioPlayer = AudioPlayer();
  MySong? _currentSong;
  bool _isPlaying = false;

  int _currentIndex = -1;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  Duration get duration => _duration;
  Duration get position => _position;

  MySong? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;

  // Constructor: load dữ liệu khi mở app
  MyMusicProvider() {
    loadSongs();
    loadTheme();

    // Lấy tổng thời lượng bài hát
    _audioPlayer.durationStream.listen((d) {
      _duration = d ?? Duration.zero;
      notifyListeners();
    });

    // Lấy vị trí hiện tại của bài hát
    _audioPlayer.positionStream.listen((p) {
      _position = p;
      notifyListeners();
    });

    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  // Phát nhạc
  Future<void> playSong(MySong song) async {
    try {
      _currentSong = song;

      // 🔥 cập nhật index hiện tại
      _currentIndex = _songs.indexOf(song);

      await _audioPlayer.setAsset(song.url);
      await _audioPlayer.play();
    } catch (e) {
      print("Lỗi phát nhạc: $e");
    }
  }

  // Tạm dừng / Tiếp tục
  Future<void> togglePlay() async {
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> nextSong() async {
    if (_songs.isEmpty) return;

    if (_currentIndex < _songs.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0; // quay lại bài đầu
    }

    await playSong(_songs[_currentIndex]);
  }

  Future<void> previousSong() async {
    if (_songs.isEmpty) return;

    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _songs.length - 1; // về bài cuối
    }

    await playSong(_songs[_currentIndex]);
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // =========================
  // 📀 SONG LIST
  // =========================
  List<MySong> _songs = [];
  List<MySong> get songs => _songs;

  // Load danh sách bài hát từ DB
  Future<void> loadSongs() async {
    final data = await _dbHelper.getSongs();

    print("DỮ LIỆU TỪ DB: $data");

    _songs = data.map((item) => MySong.fromMap(item)).toList();

    print("SỐ BÀI HÁT HIỆN CÓ: ${_songs.length}");

    notifyListeners();
  }

  // Thêm bài hát
  Future<void> addSong(String title, String artist, String url) async {
    print("ĐANG THÊM: $title - $artist - $url");

    final result = await _dbHelper.insertSong(title, artist, url);

    print("KẾT QUẢ INSERT: $result");

    await loadSongs();
  }

  // Xóa bài hát
  Future<void> deleteSong(int id) async {
    await _dbHelper.deleteSong(id);
    await loadSongs();
  }

  // Sửa bài hát
  Future<void> updateSong(
    int id,
    String title,
    String artist,
    String url,
  ) async {
    await _dbHelper.updateSong(id, title, artist, url);
    await loadSongs();
  }

  // =========================
  // 🌙 DARK MODE
  // =========================
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);

    notifyListeners();
  }
}
