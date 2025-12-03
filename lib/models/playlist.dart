/// 播放列表模型
/// 用于表示用户创建的歌单

import 'package:equatable/equatable.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/utils/pinyin_utils.dart';

class Playlist extends Equatable {
  final int? playlistId;
  final String name;
  final String? description;
  final String? coverImage;
  final bool isDefault;
  final bool isSystem;
  final int songCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<LocalSong> songs;

  const Playlist({
    this.playlistId,
    required this.name,
    this.description,
    this.coverImage,
    this.isDefault = false,
    this.isSystem = false,
    this.songCount = 0,
    this.createdAt,
    this.updatedAt,
    this.songs = const [],
  });

  // 从JSON创建Playlist
  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      playlistId: json['playlist_id'] as int?,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverImage: json['cover_image'] as String?,
      isDefault: (json['is_default'] as int?) == 1,
      isSystem: (json['is_system'] as int?) == 1,
      songCount: json['song_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['created_at'] as int)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['updated_at'] as int)
          : null,
      songs: (json['songs'] as List<dynamic>?)
              ?.map((e) => LocalSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'playlist_id': playlistId,
      'name': name,
      'description': description,
      'cover_image': coverImage,
      'is_default': isDefault ? 1 : 0,
      'is_system': isSystem ? 1 : 0,
      'song_count': songCount,
      'created_at': createdAt?.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
      'songs': songs.map((song) => song.toJson()).toList(),
    };
  }

  // 转换为数据库Map
  Map<String, dynamic> toDatabaseMap() {
    return {
      'playlist_id': playlistId,
      'name': name,
      'description': description,
      'cover_image': coverImage,
      'is_default': isDefault ? 1 : 0,
      'is_system': isSystem ? 1 : 0,
      'song_count': songCount,
      'created_at': createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  // 从数据库Map创建Playlist
  factory Playlist.fromDatabaseMap(Map<String, dynamic> map) {
    return Playlist(
      playlistId: map['playlist_id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      coverImage: map['cover_image'] as String?,
      isDefault: (map['is_default'] as int) == 1,
      isSystem: (map['is_system'] as int) == 1,
      songCount: map['song_count'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int)
          : null,
    );
  }

  // 获取拼音信息
  String get namePinyin => PinyinUtils.getPinyin(name);
  String get firstLetter => PinyinUtils.getFirstLetter(name);

  // 复制方法
  Playlist copyWith({
    int? playlistId,
    String? name,
    String? description,
    String? coverImage,
    bool? isDefault,
    bool? isSystem,
    int? songCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<LocalSong>? songs,
  }) {
    return Playlist(
      playlistId: playlistId ?? this.playlistId,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      isDefault: isDefault ?? this.isDefault,
      isSystem: isSystem ?? this.isSystem,
      songCount: songCount ?? this.songCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      songs: songs ?? this.songs,
    );
  }

  @override
  List<Object?> get props => [
        playlistId,
        name,
        description,
        coverImage,
        isDefault,
        isSystem,
        songCount,
        createdAt,
        updatedAt,
        songs,
      ];
}

/// 播放列表歌曲关联模型
class PlaylistSong {
  final int? id;
  final int playlistId;
  final String songId;
  final int position;
  final DateTime? addedAt;
  final DateTime? createdAt;

  const PlaylistSong({
    this.id,
    required this.playlistId,
    required this.songId,
    required this.position,
    this.addedAt,
    this.createdAt,
  });

  // 转换为数据库Map
  Map<String, dynamic> toDatabaseMap() {
    return {
      'id': id,
      'playlist_id': playlistId,
      'song_id': songId,
      'position': position,
      'added_at': addedAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      'created_at': createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  // 从数据库Map创建PlaylistSong
  factory PlaylistSong.fromDatabaseMap(Map<String, dynamic> map) {
    return PlaylistSong(
      id: map['id'] as int?,
      playlistId: map['playlist_id'] as int,
      songId: map['song_id'] as String,
      position: map['position'] as int,
      addedAt: map['added_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['added_at'] as int)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
    );
  }
}