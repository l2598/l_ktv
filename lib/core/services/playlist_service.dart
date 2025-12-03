/// 播放列表服务
/// 负责播放列表的增删改查操作

import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';
import 'package:l_ktv/models/playlist.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/database/sql_scripts.dart';
import 'package:l_ktv/core/services/database_service.dart';

class PlaylistService {
  final DatabaseService _databaseService = DatabaseService();

  // 单例模式
  static final PlaylistService _instance = PlaylistService._privateConstructor();
  factory PlaylistService() => _instance;
  PlaylistService._privateConstructor();

  /// 创建新播放列表
  Future<int> createPlaylist(Playlist playlist) async {
    final db = await _databaseService.database;
    
    try {
      final playlistId = await db.insert(
        SqlScripts.tablePlaylists,
        playlist.toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      
      return playlistId;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('创建播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 更新播放列表
  Future<int> updatePlaylist(Playlist playlist) async {
    final db = await _databaseService.database;
    
    try {
      final updatedRows = await db.update(
        SqlScripts.tablePlaylists,
        playlist.toDatabaseMap(),
        where: 'playlist_id = ?',
        whereArgs: [playlist.playlistId],
      );
      
      return updatedRows;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('更新播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 删除播放列表
  Future<int> deletePlaylist(int playlistId) async {
    final db = await _databaseService.database;
    
    try {
      // 开始事务
      return await db.transaction((txn) async {
        // 先删除播放列表中的歌曲关联
        await txn.delete(
          SqlScripts.tablePlaylistSongs,
          where: 'playlist_id = ?',
          whereArgs: [playlistId],
        );
        
        // 再删除播放列表
        return await txn.delete(
          SqlScripts.tablePlaylists,
          where: 'playlist_id = ?',
          whereArgs: [playlistId],
        );
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('删除播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 获取所有播放列表
  Future<List<Playlist>> getAllPlaylists() async {
    final db = await _databaseService.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        SqlScripts.tablePlaylists,
        orderBy: 'is_system DESC, updated_at DESC',
      );
      
      return List.generate(maps.length, (i) => Playlist.fromDatabaseMap(maps[i]));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取播放列表失败: $e');
      }
      return [];
    }
  }

  /// 根据ID获取播放列表
  Future<Playlist?> getPlaylistById(int playlistId) async {
    final db = await _databaseService.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        SqlScripts.tablePlaylists,
        where: 'playlist_id = ?',
        whereArgs: [playlistId],
      );
      
      if (maps.isNotEmpty) {
        final playlist = Playlist.fromDatabaseMap(maps.first);
        // 获取播放列表中的歌曲
        final songs = await getPlaylistSongs(playlistId);
        return playlist.copyWith(songs: songs);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取播放列表失败: $e');
      }
      return null;
    }
  }

  /// 获取播放列表中的歌曲
  Future<List<LocalSong>> getPlaylistSongs(int playlistId) async {
    final db = await _databaseService.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT s.* FROM ${SqlScripts.tableSongs} s
        INNER JOIN ${SqlScripts.tablePlaylistSongs} ps ON s.id = ps.song_id
        WHERE ps.playlist_id = ?
        ORDER BY ps.position ASC
      ''', [playlistId]);
      
      return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取播放列表歌曲失败: $e');
      }
      return [];
    }
  }

  /// 添加歌曲到播放列表
  Future<int> addSongToPlaylist(int playlistId, String songId) async {
    final db = await _databaseService.database;
    
    try {
      // 获取当前播放列表中的歌曲数量，作为新歌曲的位置
      final count = Sqflite.firstIntValue(await db.rawQuery('''
        SELECT COUNT(*) FROM ${SqlScripts.tablePlaylistSongs}
        WHERE playlist_id = ?
      ''', [playlistId])) ?? 0;
      
      final playlistSong = PlaylistSong(
        playlistId: playlistId,
        songId: songId,
        position: count,
      );
      
      // 添加歌曲到播放列表
      final result = await db.insert(
        SqlScripts.tablePlaylistSongs,
        playlistSong.toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      
      // 更新播放列表的歌曲数量
      if (result > 0) {
        await db.rawUpdate('''
          UPDATE ${SqlScripts.tablePlaylists}
          SET song_count = song_count + 1, updated_at = ?
          WHERE playlist_id = ?
        ''', [DateTime.now().millisecondsSinceEpoch, playlistId]);
      }
      
      return result;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('添加歌曲到播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 从播放列表中删除歌曲
  Future<int> removeSongFromPlaylist(int playlistId, String songId) async {
    final db = await _databaseService.database;
    
    try {
      // 开始事务
      return await db.transaction((txn) async {
        // 删除歌曲关联
        final deletedRows = await txn.delete(
          SqlScripts.tablePlaylistSongs,
          where: 'playlist_id = ? AND song_id = ?',
          whereArgs: [playlistId, songId],
        );
        
        if (deletedRows > 0) {
          // 更新剩余歌曲的位置
          await txn.rawUpdate('''
            UPDATE ${SqlScripts.tablePlaylistSongs}
            SET position = position - 1
            WHERE playlist_id = ? AND position > (
              SELECT position FROM ${SqlScripts.tablePlaylistSongs}
              WHERE playlist_id = ? AND song_id = ?
            )
          ''', [playlistId, playlistId, songId]);
          
          // 更新播放列表的歌曲数量
          await txn.rawUpdate('''
            UPDATE ${SqlScripts.tablePlaylists}
            SET song_count = song_count - 1, updated_at = ?
            WHERE playlist_id = ?
          ''', [DateTime.now().millisecondsSinceEpoch, playlistId]);
        }
        
        return deletedRows;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('从播放列表中删除歌曲失败: $e');
      }
      rethrow;
    }
  }

  /// 移动播放列表中的歌曲位置
  Future<int> moveSongInPlaylist(int playlistId, String songId, int newPosition) async {
    final db = await _databaseService.database;
    
    try {
      // 获取当前歌曲的位置
      final currentPosition = Sqflite.firstIntValue(await db.rawQuery('''
        SELECT position FROM ${SqlScripts.tablePlaylistSongs}
        WHERE playlist_id = ? AND song_id = ?
      ''', [playlistId, songId]));
      
      if (currentPosition == null) {
        throw Exception('歌曲不在播放列表中');
      }
      
      // 开始事务
      return await db.transaction((txn) async {
        if (newPosition > currentPosition) {
          // 向下移动：将中间的歌曲向上移动一位
          await txn.rawUpdate('''
            UPDATE ${SqlScripts.tablePlaylistSongs}
            SET position = position - 1
            WHERE playlist_id = ? AND position > ? AND position <= ?
          ''', [playlistId, currentPosition, newPosition]);
        } else if (newPosition < currentPosition) {
          // 向上移动：将中间的歌曲向下移动一位
          await txn.rawUpdate('''
            UPDATE ${SqlScripts.tablePlaylistSongs}
            SET position = position + 1
            WHERE playlist_id = ? AND position >= ? AND position < ?
          ''', [playlistId, newPosition, currentPosition]);
        } else {
          // 位置不变
          return 0;
        }
        
        // 更新目标歌曲的位置
        final updatedRows = await txn.update(
          SqlScripts.tablePlaylistSongs,
          {'position': newPosition},
          where: 'playlist_id = ? AND song_id = ?',
          whereArgs: [playlistId, songId],
        );
        
        // 更新播放列表的更新时间
        await txn.rawUpdate('''
          UPDATE ${SqlScripts.tablePlaylists}
          SET updated_at = ?
          WHERE playlist_id = ?
        ''', [DateTime.now().millisecondsSinceEpoch, playlistId]);
        
        return updatedRows;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('移动播放列表中的歌曲失败: $e');
      }
      rethrow;
    }
  }

  /// 检查歌曲是否在播放列表中
  Future<bool> isSongInPlaylist(int playlistId, String songId) async {
    final db = await _databaseService.database;
    
    try {
      final result = await db.rawQuery('''
        SELECT COUNT(*) FROM ${SqlScripts.tablePlaylistSongs}
        WHERE playlist_id = ? AND song_id = ?
      ''', [playlistId, songId]);
      
      final count = Sqflite.firstIntValue(result) ?? 0;
      return count > 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('检查歌曲是否在播放列表中失败: $e');
      }
      return false;
    }
  }

  /// 获取播放列表数量
  Future<int> getPlaylistCount() async {
    final db = await _databaseService.database;
    
    try {
      final result = await db.rawQuery('''
        SELECT COUNT(*) FROM ${SqlScripts.tablePlaylists}
      ''');
      
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取播放列表数量失败: $e');
      }
      return 0;
    }
  }

  /// 获取收藏播放列表
  Future<Playlist?> getFavoritePlaylist() async {
    final db = await _databaseService.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        SqlScripts.tablePlaylists,
        where: 'is_system = ? AND name = ?',
        whereArgs: [1, '我喜欢的音乐'],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Playlist.fromDatabaseMap(maps.first);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取收藏播放列表失败: $e');
      }
      return null;
    }
  }

  /// 获取最近播放播放列表
  Future<Playlist?> getRecentPlaylist() async {
    final db = await _databaseService.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        SqlScripts.tablePlaylists,
        where: 'is_system = ? AND name = ?',
        whereArgs: [1, '最近播放'],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Playlist.fromDatabaseMap(maps.first);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取最近播放播放列表失败: $e');
      }
      return null;
    }
  }

  /// 将数据库中的Map转换为LocalSong对象
  LocalSong _mapToLocalSong(Map<String, dynamic> map) {
    return LocalSong(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      albumId: map['album_id'] as String?,
      albumCover: map['album_cover'] as String?,
      audioUrl: map['audio_url'] as String?,
      videoUrl: map['video_url'] as String?,
      filePath: map['file_path'] as String?,
      duration: Duration(milliseconds: map['duration'] as int),
      isFavorite: (map['is_favorite'] as int) == 1,
      isTop: (map['is_top'] as int) == 1,
      addedAt: map['added_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['added_at'] as int)
          : null,
      lastPlayedAt: map['last_played_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['last_played_at'] as int)
          : null,
      playCount: map['play_count'] as int? ?? 0,
    );
  }
}