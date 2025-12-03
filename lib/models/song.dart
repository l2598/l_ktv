class Song {
  final String id;
  final String title;
  final String artist;
  final String? artistId;
  final String albumCover;
  final String audioUrl;
  final String? videoUrl;
  final Duration duration;
  bool isFavorite;
  bool isTop;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.artistId,
    required this.albumCover,
    required this.audioUrl,
    this.videoUrl,
    required this.duration,
    this.isFavorite = false,
    this.isTop = false,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      albumCover: json['albumCover'],
      audioUrl: json['audioUrl'],
      videoUrl: json['videoUrl'],
      duration: Duration(milliseconds: json['duration']),
      isFavorite: json['isFavorite'] ?? false,
      isTop: json['isTop'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'albumCover': albumCover,
      'audioUrl': audioUrl,
      'videoUrl': videoUrl,
      'duration': duration.inMilliseconds,
      'isFavorite': isFavorite,
      'isTop': isTop,
    };
  }

  Song copyWith({
    bool? isFavorite,
    bool? isTop,
  }) {
    return Song(
      id: id,
      title: title,
      artist: artist,
      albumCover: albumCover,
      audioUrl: audioUrl,
      videoUrl: videoUrl,
      duration: duration,
      isFavorite: isFavorite ?? this.isFavorite,
      isTop: isTop ?? this.isTop,
    );
  }
}

class Singer {
  final String id;
  final String name;
  final String avatar;
  final List<String> genres;

  Singer({
    required this.id,
    required this.name,
    required this.avatar,
    required this.genres,
  });

  factory Singer.fromJson(Map<String, dynamic> json) {
    return Singer(
      id: json['id'],
      name: json['name'],
      avatar: json['avatar'],
      genres: List<String>.from(json['genres']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'genres': genres,
    };
  }
}
