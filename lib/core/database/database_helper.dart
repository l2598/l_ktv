/// 数据库帮助类
/// 用于管理应用的本地数据库操作

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:l_ktv/models/artist.dart';
import 'package:l_ktv/models/song.dart';

/// 数据库帮助类
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  
  /// 数据库名称
  static const String DATABASE_NAME = 'l_ktv.db';
  
  /// 数据库版本
  static const int DATABASE_VERSION = 2;
  
  /// 歌手表
  static const String TABLE_ARTISTS = 'artists';
  
  /// 歌曲表
  static const String TABLE_SONGS = 'songs';
  
  /// 收藏歌手表
  static const String TABLE_FAVORITE_ARTISTS = 'favorite_artists';
  
  /// 播放历史表
  static const String TABLE_PLAY_HISTORY = 'play_history';
  
  /// 播放列表表
  static const String TABLE_PLAYLISTS = 'playlists';
  
  /// 播放列表歌曲关联表
  static const String TABLE_PLAYLIST_SONGS = 'playlist_songs';
  
  /// 设置表
  static const String TABLE_SETTINGS = 'settings';
  
  /// 工厂构造函数
  factory DatabaseHelper() {
    return _instance;
  }
  
  /// 内部构造函数
  DatabaseHelper._internal();
  
  /// 获取数据库实例
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    
    _database = await _initDatabase();
    return _database!;
  }
  
  /// 初始化数据库
  Future<Database> _initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, DATABASE_NAME);
    
    return await openDatabase(
      path,
      version: DATABASE_VERSION,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  /// 创建数据库表
  Future<void> _onCreate(Database db, int version) async {
    // 创建歌手表
    await db.execute('''
      CREATE TABLE $TABLE_ARTISTS (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        avatar_url TEXT,
        description TEXT,
        song_count INTEGER DEFAULT 0,
        album_count INTEGER DEFAULT 0,
        first_letter TEXT,
        genre TEXT DEFAULT '流行',
        nationality TEXT,
        birthplace TEXT,
        birthday TEXT,
        constellation TEXT,
        height TEXT,
        weight TEXT,
        blood_type TEXT,
        debut_year TEXT,
        company TEXT,
        hot_score INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // 创建歌曲表
    await db.execute('''
      CREATE TABLE $TABLE_SONGS (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        artist_id TEXT,
        album_cover TEXT,
        audio_url TEXT,
        video_url TEXT,
        duration INTEGER,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // 创建收藏歌手表
    await db.execute('''
      CREATE TABLE $TABLE_FAVORITE_ARTISTS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        artist_id TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (artist_id) REFERENCES $TABLE_ARTISTS (id) ON DELETE CASCADE
      )
    ''');
    
    // 创建播放历史表
    await db.execute('''
      CREATE TABLE $TABLE_PLAY_HISTORY (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        song_id TEXT NOT NULL,
        played_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (song_id) REFERENCES $TABLE_SONGS (id) ON DELETE CASCADE
      )
    ''');
    
    // 创建播放列表表
    await db.execute('''
      CREATE TABLE $TABLE_PLAYLISTS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        cover_url TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // 创建播放列表歌曲关联表
    await db.execute('''
      CREATE TABLE $TABLE_PLAYLIST_SONGS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        playlist_id INTEGER NOT NULL,
        song_id TEXT NOT NULL,
        position INTEGER NOT NULL,
        added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (playlist_id) REFERENCES $TABLE_PLAYLISTS (id) ON DELETE CASCADE,
        FOREIGN KEY (song_id) REFERENCES $TABLE_SONGS (id) ON DELETE CASCADE,
        UNIQUE (playlist_id, song_id)
      )
    ''');
    
    // 创建设置表
    await db.execute('''
      CREATE TABLE $TABLE_SETTINGS (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    
    // 创建索引
    await db.execute('CREATE INDEX idx_artists_name ON $TABLE_ARTISTS (name)');
    await db.execute('CREATE INDEX idx_artists_first_letter ON $TABLE_ARTISTS (first_letter)');
    await db.execute('CREATE INDEX idx_artists_genre ON $TABLE_ARTISTS (genre)');
    await db.execute('CREATE INDEX idx_artists_hot_score ON $TABLE_ARTISTS (hot_score)');
    await db.execute('CREATE INDEX idx_songs_title ON $TABLE_SONGS (title)');
    await db.execute('CREATE INDEX idx_songs_artist ON $TABLE_SONGS (artist)');
    await db.execute('CREATE INDEX idx_play_history_played_at ON $TABLE_PLAY_HISTORY (played_at)');
    await db.execute('CREATE INDEX idx_playlist_songs_position ON $TABLE_PLAYLIST_SONGS (position)');
  }
  
  /// 升级数据库
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 升级到版本2，添加歌手详细信息字段
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN genre TEXT DEFAULT "流行"');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN nationality TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN birthplace TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN birthday TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN constellation TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN height TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN weight TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN blood_type TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN debut_year TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN company TEXT');
      await db.execute('ALTER TABLE $TABLE_ARTISTS ADD COLUMN hot_score INTEGER DEFAULT 0');
      
      // 创建索引
      await db.execute('CREATE INDEX IF NOT EXISTS idx_artists_genre ON $TABLE_ARTISTS (genre)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_artists_hot_score ON $TABLE_ARTISTS (hot_score)');
    }
  }
  
  /// 清空表
  Future<void> clearTable(String tableName) async {
    final db = await database;
    await db.execute('DELETE FROM $tableName');
  }
  
  /// 插入或更新歌手
  Future<int> insertArtist(Artist artist) async {
    final db = await database;
    
    try {
      return await db.insert(
        TABLE_ARTISTS,
        {
          'id': artist.id,
          'name': artist.name,
          'avatar_url': artist.avatarUrl,
          'description': artist.description,
          'song_count': artist.songCount,
          'album_count': artist.albumCount,
          'first_letter': artist.firstLetter,
          'genre': artist.genre,
          'nationality': artist.nationality,
          'birthplace': artist.birthplace,
          'birthday': artist.birthday,
          'constellation': artist.constellation,
          'height': artist.height,
          'weight': artist.weight,
          'blood_type': artist.bloodType,
          'debut_year': artist.debutYear,
          'company': artist.company,
          'hot_score': artist.hotScore,
          'updated_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting artist: $e');
      return -1;
    }
  }
  
  /// 获取所有歌手
  Future<List<Artist>> getAllArtists() async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        orderBy: 'name',
      );
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
        );
      });
    } catch (e) {
      print('Error getting all artists: $e');
      return [];
    }
  }
  
  /// 根据ID获取歌手
  Future<Artist?> getArtistById(String id) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Artist(
          id: maps[0]['id'],
          name: maps[0]['name'],
          avatarUrl: maps[0]['avatar_url'],
          description: maps[0]['description'],
          songCount: maps[0]['song_count'] ?? 0,
          albumCount: maps[0]['album_count'] ?? 0,
          firstLetter: maps[0]['first_letter'],
          genre: maps[0]['genre'] ?? '流行',
          nationality: maps[0]['nationality'] ?? '',
          birthplace: maps[0]['birthplace'] ?? '',
          birthday: maps[0]['birthday'] ?? '',
          constellation: maps[0]['constellation'] ?? '',
          height: maps[0]['height'] ?? '',
          weight: maps[0]['weight'] ?? '',
          bloodType: maps[0]['blood_type'] ?? '',
          debutYear: maps[0]['debut_year'] ?? '',
          company: maps[0]['company'] ?? '',
          hotScore: maps[0]['hot_score'] ?? 0,
        );
      }
      
      return null;
    } catch (e) {
      print('Error getting artist by id: $e');
      return null;
    }
  }
  
  /// 根据名称搜索歌手
  Future<List<Artist>> searchArtistsByName(String name) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        where: 'name LIKE ?',
        whereArgs: ['%$name%'],
        orderBy: 'name',
      );
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
        );
      });
    } catch (e) {
      print('Error searching artists by name: $e');
      return [];
    }
  }
  
  /// 根据首字母获取歌手
  Future<List<Artist>> getArtistsByFirstLetter(String letter) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        where: 'first_letter = ?',
        whereArgs: [letter],
        orderBy: 'name',
      );
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
        );
      });
    } catch (e) {
      print('Error getting artists by first letter: $e');
      return [];
    }
  }
  
  /// 根据类型获取歌手
  Future<List<Artist>> getArtistsByGenre(String genre) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        where: 'genre = ?',
        whereArgs: [genre],
        orderBy: 'name',
      );
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
        );
      });
    } catch (e) {
      print('Error getting artists by genre: $e');
      return [];
    }
  }
  
  /// 获取热门歌手
  Future<List<Artist>> getHotArtists({int limit = 20}) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_ARTISTS,
        orderBy: 'hot_score DESC',
        limit: limit,
      );
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
        );
      });
    } catch (e) {
      print('Error getting hot artists: $e');
      return [];
    }
  }
  
  /// 获取所有歌手类型
  Future<List<String>> getAllGenres() async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery(
        'SELECT DISTINCT genre FROM $TABLE_ARTISTS WHERE genre IS NOT NULL AND genre != "" ORDER BY genre',
      );
      
      return List.generate(maps.length, (i) {
        return maps[i]['genre'] as String;
      });
    } catch (e) {
      print('Error getting all genres: $e');
      return [];
    }
  }
  
  /// 添加歌手到收藏
  Future<int> addArtistToFavorites(String artistId) async {
    final db = await database;
    
    try {
      return await db.insert(
        TABLE_FAVORITE_ARTISTS,
        {
          'artist_id': artistId,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } catch (e) {
      print('Error adding artist to favorites: $e');
      return -1;
    }
  }
  
  /// 从收藏中移除歌手
  Future<int> removeArtistFromFavorites(String artistId) async {
    final db = await database;
    
    try {
      return await db.delete(
        TABLE_FAVORITE_ARTISTS,
        where: 'artist_id = ?',
        whereArgs: [artistId],
      );
    } catch (e) {
      print('Error removing artist from favorites: $e');
      return -1;
    }
  }
  
  /// 获取收藏的歌手
  Future<List<Artist>> getFavoriteArtists() async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT a.* FROM $TABLE_ARTISTS a
        INNER JOIN $TABLE_FAVORITE_ARTISTS f ON a.id = f.artist_id
        ORDER BY f.created_at DESC
      ''');
      
      return List.generate(maps.length, (i) {
        return Artist(
          id: maps[i]['id'],
          name: maps[i]['name'],
          avatarUrl: maps[i]['avatar_url'],
          description: maps[i]['description'],
          songCount: maps[i]['song_count'] ?? 0,
          albumCount: maps[i]['album_count'] ?? 0,
          firstLetter: maps[i]['first_letter'],
          genre: maps[i]['genre'] ?? '流行',
          nationality: maps[i]['nationality'] ?? '',
          birthplace: maps[i]['birthplace'] ?? '',
          birthday: maps[i]['birthday'] ?? '',
          constellation: maps[i]['constellation'] ?? '',
          height: maps[i]['height'] ?? '',
          weight: maps[i]['weight'] ?? '',
          bloodType: maps[i]['blood_type'] ?? '',
          debutYear: maps[i]['debut_year'] ?? '',
          company: maps[i]['company'] ?? '',
          hotScore: maps[i]['hot_score'] ?? 0,
          isFavorite: true,
        );
      });
    } catch (e) {
      print('Error getting favorite artists: $e');
      return [];
    }
  }
  
  /// 检查歌手是否已收藏
  Future<bool> isArtistFavorite(String artistId) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_FAVORITE_ARTISTS,
        where: 'artist_id = ?',
        whereArgs: [artistId],
        limit: 1,
      );
      
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking if artist is favorite: $e');
      return false;
    }
  }
  
  /// 插入或更新歌曲
  Future<int> insertSong(Song song) async {
    final db = await database;
    
    try {
      return await db.insert(
        TABLE_SONGS,
        {
          'id': song.id,
          'title': song.title,
          'artist': song.artist,
          'artist_id': song.artistId,
          'album_cover': song.albumCover,
          'audio_url': song.audioUrl,
          'video_url': song.videoUrl,
          'duration': song.duration.inMilliseconds,
          'updated_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting song: $e');
      return -1;
    }
  }
  
  /// 根据歌手ID获取歌曲
  Future<List<Song>> getSongsByArtistId(String artistId) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        TABLE_SONGS,
        where: 'artist_id = ?',
        whereArgs: [artistId],
        orderBy: 'title',
      );
      
      return List.generate(maps.length, (i) {
        return Song(
          id: maps[i]['id'],
          title: maps[i]['title'],
          artist: maps[i]['artist'],
          artistId: maps[i]['artist_id'],
          albumCover: maps[i]['album_cover'],
          audioUrl: maps[i]['audio_url'],
          videoUrl: maps[i]['video_url'],
          duration: maps[i]['duration'] != null 
              ? Duration(milliseconds: maps[i]['duration'])
              : Duration.zero,
        );
      });
    } catch (e) {
      print('Error getting songs by artist id: $e');
      return [];
    }
  }
  
  /// 关闭数据库连接
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}