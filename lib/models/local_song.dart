import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;

class LocalSong {
  final String id;
  final String title;
  final String artist;
  final String? albumCover;
  final String? audioUrl;
  final String? videoUrl;
  final String? filePath;
  final String? albumId;
  final Duration duration;
  final bool isFavorite;
  final bool isTop;
  final DateTime? addedAt;
  final DateTime? lastPlayedAt;
  final int playCount;
  final FileSystemEntityType? fileType;
  final DateTime? lastModified;
  final String? titlePinyin;
  final String? artistPinyin;
  final String? titleFirstLetter;
  final String? artistFirstLetter;

  LocalSong({
    required this.id,
    required this.title,
    required this.artist,
    this.albumCover,
    this.audioUrl,
    this.videoUrl,
    this.filePath,
    this.albumId,
    required this.duration,
    this.isFavorite = false,
    this.isTop = false,
    this.addedAt,
    this.lastPlayedAt,
    this.playCount = 0,
    this.fileType,
    this.lastModified,
    this.titlePinyin="",
    this.artistPinyin="",
    this.titleFirstLetter="",
    this.artistFirstLetter="",
  });

  // 获取文件名（不包含路径）
  String get fileName => filePath != null ? p.basename(filePath!) : '';

  // 获取文件扩展名
  String get fileExtension => filePath != null ? p.extension(filePath!).toLowerCase() : '';

  // 判断是否为视频文件
  bool get isVideo => filePath != null && 
      ['.mp4', '.mkv', '.avi', '.mov', '.flv', '.wmv'].contains(fileExtension);

  // 判断是否为音频文件
  bool get isAudio => filePath != null && 
      ['.mp3', '.wav', '.flac', '.aac', '.ogg', '.wma'].contains(fileExtension);

  // 判断是否为本地文件
  bool get isLocalFile => filePath != null && File(filePath!).existsSync();

  // 判断是否为本地文件（与isLocalFile相同，为了兼容性）
  bool get isLocal => isLocalFile;

  // 判断是否为在线文件
  bool get isOnline => filePath == null && (audioUrl != null || videoUrl != null);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'albumId': albumId,
      'albumCover': albumCover,
      'audioUrl': audioUrl,
      'videoUrl': videoUrl,
      'filePath': filePath,
      'duration': duration.inMilliseconds ?? 0,
      'isFavorite': isFavorite,
      'isTop': isTop,
      'addedAt': addedAt?.millisecondsSinceEpoch,
      'lastPlayedAt': lastPlayedAt?.millisecondsSinceEpoch,
      'playCount': playCount,
      'fileType': fileType?.toString(),
      'lastModified': lastModified?.millisecondsSinceEpoch,
      'titlePinyin': titlePinyin,
      'artistPinyin': artistPinyin,
      'titleFirstLetter': titleFirstLetter,
      'artistFirstLetter': artistFirstLetter,
    };
  }

  factory LocalSong.fromJson(Map<String, dynamic> json) {
    return LocalSong(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      albumId: json['albumId'],
      albumCover: json['albumCover'],
      audioUrl: json['audioUrl'],
      videoUrl: json['videoUrl'],
      filePath: json['filePath'],
      duration: Duration(milliseconds: json['duration'] ?? 0),
      isFavorite: json['isFavorite'] ?? false,
      isTop: json['isTop'] ?? false,
      addedAt: json['addedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['addedAt'])
          : null,
      lastPlayedAt: json['lastPlayedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastPlayedAt'])
          : null,
      playCount: json['playCount'] ?? 0,
      fileType: json['fileType'] != null 
          ? FileSystemEntityType.file
          : null,
      lastModified: json['lastModified'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastModified'])
          : null,
      titlePinyin: json['titlePinyin'],
      artistPinyin: json['artistPinyin'],
      titleFirstLetter: json['titleFirstLetter'],
      artistFirstLetter: json['artistFirstLetter'],
    );
  }

  // 复制方法，用于更新属性
  LocalSong copyWith({
    String? id,
    String? title,
    String? artist,
    String? albumCover,
    String? audioUrl,
    String? videoUrl,
    String? filePath,
    String? albumId,
    Duration? duration,
    bool? isFavorite,
    bool? isTop,
    DateTime? addedAt,
    DateTime? lastPlayedAt,
    int? playCount,
    FileSystemEntityType? fileType,
    DateTime? lastModified,
    String? titlePinyin,
    String? artistPinyin,
    String? titleFirstLetter,
    String? artistFirstLetter,
  }) {
    return LocalSong(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      albumCover: albumCover ?? this.albumCover,
      audioUrl: audioUrl ?? this.audioUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      filePath: filePath ?? this.filePath,
      albumId: albumId ?? this.albumId,
      duration: duration ?? this.duration,
      isFavorite: isFavorite ?? this.isFavorite,
      isTop: isTop ?? this.isTop,
      addedAt: addedAt ?? this.addedAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      playCount: playCount ?? this.playCount,
      fileType: fileType ?? this.fileType,
      lastModified: lastModified ?? this.lastModified,
      titlePinyin: titlePinyin ?? this.titlePinyin,
      artistPinyin: artistPinyin ?? this.artistPinyin,
      titleFirstLetter: titleFirstLetter ?? this.titleFirstLetter,
      artistFirstLetter: artistFirstLetter ?? this.artistFirstLetter,
    );
  }
}