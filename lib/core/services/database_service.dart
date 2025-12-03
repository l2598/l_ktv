import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/models/artist.dart';
import 'package:l_ktv/core/utils/pinyin_utils.dart';
import 'package:l_ktv/core/database/sql_scripts.dart';
import 'package:l_ktv/core/database/database_migration.dart';


// 表名常量
const String tableSongs = SqlScripts.tableSongs;
const String tableSyncStatus = SqlScripts.tableSyncStatus;

// 列名常量
const String columnId = 'id';
const String columnTitle = 'title';
const String columnArtist = 'artist';
const String columnAlbumCover = 'album_cover';
const String columnAudioUrl = 'audio_url';
const String columnVideoUrl = 'video_url';
const String columnDuration = 'duration';
const String columnIsFavorite = 'is_favorite';
const String columnIsTop = 'is_top';
const String columnAddedAt = 'added_at';
const String columnLastPlayedAt = 'last_played_at';
const String columnPlayCount = 'play_count';
const String columnSyncId = 'sync_id';
const String columnLastSyncTime = 'last_sync_time';
const String columnSyncStatus = 'status';
const String columnTotalSongs = 'total_songs';
const String columnSyncedSongs = 'synced_songs';

class DatabaseService {
  static const String databaseName = 'ktv_songs.db';
  static const int databaseVersion = SqlScripts.databaseVersion;

  // 单例模式
  static final DatabaseService _instance = DatabaseService._privateConstructor();
  factory DatabaseService() => _instance;
  DatabaseService._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, databaseName);

    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: (db, version) async {
        await DatabaseMigration.initialize(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await DatabaseMigration.migrate(db, oldVersion, newVersion);
      },
    );
  }

  // 获取数据库信息
  Future<Map<String, dynamic>> getDatabaseInfo() async {
    final db = await database;
    return await DatabaseMigration.getDatabaseInfo(db);
  }

  // 优化数据库
  Future<void> optimizeDatabase() async {
    final db = await database;
    await DatabaseMigration.optimize(db);
  }

  // 清理数据库
  Future<void> cleanupDatabase() async {
    final db = await database;
    await DatabaseMigration.cleanup(db);
    await DatabaseMigration.initialize(db);
  }

  // 插入或更新歌曲
  Future<int> insertOrUpdateSong(LocalSong song) async {
    final db = await database;
    
    // 生成拼音信息
    final titlePinyin = PinyinUtils.getPinyin(song.title);
    final artistPinyin = PinyinUtils.getPinyin(song.artist);
    final titleFirstLetter = PinyinUtils.getFirstLetter(song.title);
    final artistFirstLetter = PinyinUtils.getFirstLetter(song.artist);

    final songMap = {
      'id': song.id,
      'title': song.title,
      'artist': song.artist,
      'album_id': song.albumId,
      'album_cover': song.albumCover,
      'audio_url': song.audioUrl,
      'video_url': song.videoUrl,
      'file_path': song.filePath,
      'duration': song.duration.inMilliseconds,
      'title_pinyin': titlePinyin,
      'artist_pinyin': artistPinyin,
      'title_first_letter': titleFirstLetter,
      'artist_first_letter': artistFirstLetter,
      'is_favorite': song.isFavorite ? 1 : 0,
      'is_top': song.isTop ? 1 : 0,
      'added_at': song.addedAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      'last_played_at': song.lastPlayedAt?.millisecondsSinceEpoch,
      'play_count': song.playCount,
      'is_local': song.isLocal ? 1 : 0,
      'is_online': song.isOnline ? 1 : 0,
      'status': 'available',
      'modified_at': DateTime.now().millisecondsSinceEpoch,
    };

    // 检查歌曲是否已存在
    final existingSongs = await db.query(
      tableSongs,
      where: '$columnId = ?',
      whereArgs: [song.id],
    );

    if (existingSongs.isNotEmpty) {
      // 更新现有歌曲
      return await db.update(
        tableSongs,
        songMap,
        where: '$columnId = ?',
        whereArgs: [song.id],
      );
    } else {
      // 插入新歌曲
      return await db.insert(tableSongs, songMap);
    }
  }

  // 批量插入歌曲
  Future<int> batchInsertSongs(List<LocalSong> songs) async {
    final db = await database;
    final batch = db.batch();
    
    for (final song in songs) {
      // 生成拼音信息
      final titlePinyin = PinyinUtils.getPinyin(song.title);
      final artistPinyin = PinyinUtils.getPinyin(song.artist);
      final titleFirstLetter = PinyinUtils.getFirstLetter(song.title);
      final artistFirstLetter = PinyinUtils.getFirstLetter(song.artist);

      final songMap = {
        'id': song.id,
        'title': song.title,
        'artist': song.artist,
        'album_id': song.albumId,
        'album_cover': song.albumCover,
        'audio_url': song.audioUrl,
        'video_url': song.videoUrl,
        'file_path': song.filePath,
        'duration': song.duration.inMilliseconds,
        'title_pinyin': titlePinyin,
        'artist_pinyin': artistPinyin,
        'title_first_letter': titleFirstLetter,
        'artist_first_letter': artistFirstLetter,
        'is_favorite': song.isFavorite ? 1 : 0,
        'is_top': song.isTop ? 1 : 0,
        'added_at': song.addedAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
        'last_played_at': song.lastPlayedAt?.millisecondsSinceEpoch,
        'play_count': song.playCount,
        'is_local': song.isLocal ? 1 : 0,
        'is_online': song.isOnline ? 1 : 0,
        'status': 'available',
        'modified_at': DateTime.now().millisecondsSinceEpoch,
      };

      batch.insert(
        tableSongs,
        songMap,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final results = await batch.commit();
    return results.length;
  }

  // 删除歌曲
  Future<int> deleteSong(String songId) async {
    final db = await database;
    return await db.delete(
      SqlScripts.tableSongs,
      where: 'id = ?',
      whereArgs: [songId],
    );
  }

  // 获取所有歌曲
  Future<List<LocalSong>> getAllSongs({int limit = 100, int offset = 0}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      orderBy: 'title ASC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
  }

  // 根据ID获取歌曲
  Future<LocalSong?> getSongById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return _mapToLocalSong(maps.first);
    }
    return null;
  }

  // 根据拼音首字母获取歌曲
  Future<List<LocalSong>> getSongsByFirstLetter(String firstLetter) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      where: 'title_first_letter = ? OR artist_first_letter = ?',
      whereArgs: [firstLetter, firstLetter],
      orderBy: 'title ASC',
    );

    return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
  }

  // 搜索歌曲
  Future<List<LocalSong>> searchSongs(String keyword) async {
    final db = await database;
    
    // 生成关键词的拼音用于搜索
    final keywordPinyin = PinyinUtils.getPinyin(keyword);
    
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      where: '''
        title LIKE ? OR 
        artist LIKE ? OR 
        title_pinyin LIKE ? OR 
        artist_pinyin LIKE ?
      ''',
      whereArgs: [
        '%$keyword%',
        '%$keyword%',
        '%$keywordPinyin%',
        '%$keywordPinyin%',
      ],
      orderBy: '''
        CASE 
          WHEN title LIKE '$keyword%' THEN 0
          WHEN artist LIKE '$keyword%' THEN 1
          WHEN title_pinyin LIKE '$keywordPinyin%' THEN 2
          ELSE 3
        END, title ASC
      ''',
    );

    return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
  }

  // 获取收藏的歌曲
  Future<List<LocalSong>> getFavoriteSongs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'title ASC',
    );

    return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
  }

  // 获取置顶的歌曲
  Future<List<LocalSong>> getTopSongs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      where: 'is_top = ?',
      whereArgs: [1],
      orderBy: 'added_at DESC',
    );

    return List.generate(maps.length, (i) => _mapToLocalSong(maps[i]));
  }

  // 更新歌曲收藏状态
  Future<int> updateFavoriteStatus(String songId, bool isFavorite) async {
    final db = await database;
    return await db.update(
      SqlScripts.tableSongs,
      {'is_favorite': isFavorite ? 1 : 0, 'modified_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [songId],
    );
  }

  // 更新歌曲置顶状态
  Future<int> updateTopStatus(String songId, bool isTop) async {
    final db = await database;
    return await db.update(
      SqlScripts.tableSongs,
      {'is_top': isTop ? 1 : 0, 'modified_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [songId],
    );
  }

  // 更新歌曲播放信息
  Future<int> updatePlayInfo(String songId) async {
    final db = await database;
    
    // 获取当前播放次数
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableSongs,
      columns: ['play_count'],
      where: 'id = ?',
      whereArgs: [songId],
    );
    
    int playCount = 0;
    if (maps.isNotEmpty) {
      playCount = (maps.first['play_count'] as int?) ?? 0;
    }
    
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // 更新播放信息
    final result = await db.update(
      SqlScripts.tableSongs,
      {
        'last_played_at': now,
        'play_count': playCount + 1,
        'modified_at': now,
      },
      where: 'id = ?',
      whereArgs: [songId],
    );
    
    // 记录播放历史
    await db.insert(
      SqlScripts.tablePlayHistory,
      {
        'song_id': songId,
        'played_at': now,
        'duration': null,
        'progress': 0,
      },
    );
    
    return result;
  }

  // 获取歌曲总数
  Future<int> getTotalSongsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM ${SqlScripts.tableSongs}');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // 清空所有歌曲
  Future<int> clearAllSongs() async {
    final db = await database;
    return await db.delete(SqlScripts.tableSongs);
  }

  // 歌手相关方法
  Future<int> insertArtist(Artist artist) async {
    final db = await database;
    return await db.insert(SqlScripts.tableArtists, {
      'id': artist.id,
      'name': artist.name,
      'avatar': artist.avatar,
      'avatar_url': artist.avatarUrl,
      'bio': artist.bio,
      'description': artist.description,
      'gender': artist.gender,
      'birthplace': artist.birthplace,
      'birthday': artist.birthday,
      'constellation': artist.constellation,
      'nationality': artist.nationality,
      'height': artist.height,
      'weight': artist.weight,
      'blood_type': artist.bloodType,
      'agency': artist.agency,
      'company': artist.company,
      'debut_year': artist.debutYear,
      'music_platform': artist.musicPlatform,
      'pinyin': artist.pinyin,
      'first_letter': artist.firstLetter,
      'genre': artist.genre,
      'song_count': artist.songCount,
      'album_count': artist.albumCount,
      'hot_score': artist.hotScore,
      'is_favorite': artist.isFavorite ? 1 : 0,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<Artist?> getArtistById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableArtists,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Artist(
        id: maps[0]['id'],
        name: maps[0]['name'],
        avatar: maps[0]['avatar'],
        avatarUrl: maps[0]['avatar_url'],
        bio: maps[0]['bio'],
        description: maps[0]['description'],
        gender: maps[0]['gender'],
        birthplace: maps[0]['birthplace'],
        birthday: maps[0]['birthday'],
        constellation: maps[0]['constellation'],
        nationality: maps[0]['nationality'],
        height: maps[0]['height'],
        weight: maps[0]['weight'],
        bloodType: maps[0]['blood_type'],
        agency: maps[0]['agency'],
        company: maps[0]['company'],
        debutYear: maps[0]['debut_year'],
        musicPlatform: maps[0]['music_platform'],
        pinyin: maps[0]['pinyin'],
        firstLetter: maps[0]['first_letter'],
        genre: maps[0]['genre'],
        songCount: maps[0]['song_count'] ?? 0,
        albumCount: maps[0]['album_count'] ?? 0,
        hotScore: maps[0]['hot_score'] ?? 0,
        isFavorite: maps[0]['is_favorite'] == 1,
      );
    }
    return null;
  }

  Future<List<Artist>> getFavoriteArtists() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableArtists,
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) => _mapToArtist(maps[i]));
  }

  // 获取所有歌手
  Future<List<Artist>> getAllArtists() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableArtists,
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) => _mapToArtist(maps[i]));
  }

  // 根据拼音首字母获取歌手
  Future<List<Artist>> getArtistsByFirstLetter(String firstLetter) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableArtists,
      where: 'first_letter = ?',
      whereArgs: [firstLetter],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) => _mapToArtist(maps[i]));
  }

  // 搜索歌手
  Future<List<Artist>> searchArtists(String keyword) async {
    final db = await database;
    
    // 生成关键词的拼音用于搜索
    final keywordPinyin = PinyinUtils.getPinyin(keyword);
    
    final List<Map<String, dynamic>> maps = await db.query(
      SqlScripts.tableArtists,
      where: '''
        name LIKE ? OR 
        pinyin LIKE ?
      ''',
      whereArgs: [
        '%$keyword%',
        '%$keywordPinyin%',
      ],
      orderBy: '''
        CASE 
          WHEN name LIKE '$keyword%' THEN 0
          WHEN pinyin LIKE '$keywordPinyin%' THEN 1
          ELSE 2
        END, name ASC
      ''',
    );

    return List.generate(maps.length, (i) => _mapToArtist(maps[i]));
  }

  Future<int> updateArtistFavoriteStatus(String artistId, bool isFavorite) async {
    final db = await database;
    return await db.update(
      SqlScripts.tableArtists,
      {
        'is_favorite': isFavorite ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [artistId],
    );
  }

  // 从远程同步歌曲到本地
  Future<Map<String, dynamic>> syncSongsFromRemote({
    required String syncUrl,
    required Function(int, int) onProgress,
  }) async {
    final db = await database;
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      // 更新同步状态为进行中
      await db.update(
        SqlScripts.tableSyncStatus,
        {
          'last_sync_time': startTime,
          'status': 'syncing',
          'total_songs': 0,
          'synced_songs': 0,
          'sync_url': syncUrl,
          'sync_type': 'full',
          'error_message': null,
        },
        where: 'sync_id = ?',
        whereArgs: [1],
      );

      // 模拟从远程获取歌曲列表
      // 在实际应用中，这里应该是从API获取数据
      final response = await http.get(Uri.parse(syncUrl));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> songList = data['songs'] ?? [];
        final totalSongs = songList.length;
        
        // 更新总歌曲数
        await db.update(
          SqlScripts.tableSyncStatus,
          {'total_songs': totalSongs},
          where: 'sync_id = ?',
          whereArgs: [1],
        );

        // 批量插入歌曲
        int syncedCount = 0;
        const batchSize = 50;
        
        for (int i = 0; i < songList.length; i += batchSize) {
          final end = (i + batchSize < songList.length) ? i + batchSize : songList.length;
          final batch = songList.sublist(i, end);
          
          final List<LocalSong> localSongs = batch.map((songData) {
            return LocalSong.fromJson(songData as Map<String, dynamic>);
          }).toList();
          
          await batchInsertSongs(localSongs);
          syncedCount += localSongs.length;
          
          // 更新同步进度
          await db.update(
            SqlScripts.tableSyncStatus,
            {'synced_songs': syncedCount},
            where: 'sync_id = ?',
            whereArgs: [1],
          );
          
          // 回调进度
          onProgress(syncedCount, totalSongs);
          
          // 短暂延迟，避免UI阻塞
          await Future.delayed(const Duration(milliseconds: 100));
        }

        // 更新同步状态为完成
        await db.update(
          SqlScripts.tableSyncStatus,
          {
            'last_sync_time': DateTime.now().millisecondsSinceEpoch,
            'status': 'completed',
            'total_songs': totalSongs,
            'synced_songs': syncedCount,
            'duration': DateTime.now().millisecondsSinceEpoch - startTime,
            'updated_at': DateTime.now().millisecondsSinceEpoch,
          },
          where: 'sync_id = ?',
          whereArgs: [1],
        );

        return {
          'status': 'success',
          'message': '同步完成',
          'totalSongs': totalSongs,
          'syncedSongs': syncedCount,
          'syncTime': DateTime.now().millisecondsSinceEpoch - startTime,
        };
      } else {
        // 更新同步状态为失败
        await db.update(
          SqlScripts.tableSyncStatus,
          {
            'last_sync_time': DateTime.now().millisecondsSinceEpoch,
            'status': 'failed',
            'error_message': 'HTTP ${response.statusCode}',
            'duration': DateTime.now().millisecondsSinceEpoch - startTime,
            'updated_at': DateTime.now().millisecondsSinceEpoch,
          },
          where: 'sync_id = ?',
          whereArgs: [1],
        );

        return {
          'status': 'error',
          'message': '同步失败: HTTP ${response.statusCode}',
        };
      }
    } catch (e) {
      // 更新同步状态为失败
      await db.update(
        tableSyncStatus,
        {
          columnLastSyncTime: DateTime.now().millisecondsSinceEpoch,
          columnSyncStatus: 'failed',
        },
        where: '$columnSyncId = ?',
        whereArgs: [1],
      );

      return {
        'status': 'error',
        'message': '同步失败: $e',
      };
    }
  }

  // 获取同步状态
  Future<Map<String, dynamic>> getSyncStatus() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableSyncStatus,
      where: '$columnSyncId = ?',
      whereArgs: [1],
    );

    if (maps.isNotEmpty) {
      final status = maps.first;
      return {
        'lastSyncTime': status[columnLastSyncTime],
        'status': status[columnSyncStatus],
        'totalSongs': status[columnTotalSongs],
        'syncedSongs': status[columnSyncedSongs],
      };
    }

    return {
      'lastSyncTime': 0,
      'status': 'never',
      'totalSongs': 0,
      'syncedSongs': 0,
    };
  }

  // 将数据库中的Map转换为LocalSong对象
  LocalSong _mapToLocalSong(Map<String, dynamic> map) {
    return LocalSong(
      id: map[columnId],
      title: map[columnTitle],
      artist: map[columnArtist],
      albumCover: map[columnAlbumCover],
      audioUrl: map[columnAudioUrl],
      videoUrl: map[columnVideoUrl],
      duration: Duration(milliseconds: map[columnDuration]),
      isFavorite: map[columnIsFavorite] == 1,
      isTop: map[columnIsTop] == 1,
      addedAt: map[columnAddedAt] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map[columnAddedAt])
          : null,
      lastPlayedAt: map[columnLastPlayedAt] != null
          ? DateTime.fromMillisecondsSinceEpoch(map[columnLastPlayedAt])
          : null,
      playCount: map[columnPlayCount] ?? 0,
    );
  }

  // 将数据库中的Map转换为Artist对象
  Artist _mapToArtist(Map<String, dynamic> map) {
    return Artist(
      id: map['id'],
      name: map['name'],
      avatar: map['avatar'],
      avatarUrl: map['avatar_url'],
      bio: map['bio'],
      description: map['description'],
      gender: map['gender'],
      birthplace: map['birthplace'],
      birthday: map['birthday'],
      constellation: map['constellation'],
      nationality: map['nationality'],
      height: map['height'],
      weight: map['weight'],
      bloodType: map['blood_type'],
      agency: map['agency'],
      company: map['company'],
      debutYear: map['debut_year'],
      musicPlatform: map['music_platform'],
      pinyin: map['pinyin'],
      firstLetter: map['first_letter'],
      genre: map['genre'],
      songCount: map['song_count'] ?? 0,
      albumCount: map['album_count'] ?? 0,
      hotScore: map['hot_score'] ?? 0,
      isFavorite: map['is_favorite'] == 1,
    );
  }
}