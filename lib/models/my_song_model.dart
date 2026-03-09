class MySong {
  final int? id;
  final String title;
  final String artist;
  final String url; // Đường dẫn nhạc

  MySong({
    this.id,
    required this.title,
    required this.artist,
    required this.url,
  });

  // Chuyển từ Map (SQLite) sang Object Dart
  factory MySong.fromMap(Map<String, dynamic> json) => MySong(
    id: json['id'],
    title: json['title'],
    artist: json['artist'],
    url: json['url'] ?? '',
  );

  // Chuyển từ Object Dart sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'artist': artist,
    'url': url,
  };
}
