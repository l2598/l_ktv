/// KTV应用数据库SQL脚本
/// 包含建表语句、索引创建和初始数据插入

class SqlScripts {
  // 数据库版本
  static const int databaseVersion = 1;

  // 表名
  static const String tableSongs = 'songs';
  static const String tableSyncStatus = 'sync_status';
  static const String tablePlayHistory = 'play_history';
  static const String tablePlaylists = 'playlists';
  static const String tablePlaylistSongs = 'playlist_songs';
  static const String tableSettings = 'settings';
  static const String tableSingers = 'singers';
  static const String tableAlbums = 'albums';
  static const String tableLyrics = 'lyrics';
   static const String tableArtists = 'singers'; 

  // 建表语句

  /// 创建歌曲表
  static const String createTableSongs = '''
    CREATE TABLE IF NOT EXISTS $tableSongs (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      artist TEXT NOT NULL,
      album_id TEXT,
      album_cover TEXT,
      audio_url TEXT,
      video_url TEXT,
      file_path TEXT,
      duration INTEGER NOT NULL,
      title_pinyin TEXT,
      artist_pinyin TEXT,
      title_first_letter TEXT,
      artist_first_letter TEXT,
      is_favorite INTEGER DEFAULT 0,
      is_top INTEGER DEFAULT 0,
      added_at INTEGER,
      last_played_at INTEGER,
      play_count INTEGER DEFAULT 0,
      file_size INTEGER,
      bitrate INTEGER,
      sample_rate INTEGER,
      channels INTEGER,
      codec TEXT,
      format TEXT,
      is_local INTEGER DEFAULT 0,
      is_online INTEGER DEFAULT 0,
      status TEXT DEFAULT 'available',
      cover_hash TEXT,
      audio_hash TEXT,
      video_hash TEXT,
      modified_at INTEGER,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP
    );
  ''';

  /// 创建同步状态表
  static const String createTableSyncStatus = '''
    CREATE TABLE IF NOT EXISTS $tableSyncStatus (
      sync_id INTEGER PRIMARY KEY AUTOINCREMENT,
      last_sync_time INTEGER NOT NULL,
      status TEXT NOT NULL,
      total_songs INTEGER DEFAULT 0,
      synced_songs INTEGER DEFAULT 0,
      failed_songs INTEGER DEFAULT 0,
      sync_url TEXT,
      sync_type TEXT DEFAULT 'full',
      error_message TEXT,
      duration INTEGER,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP
    );
  ''';

  /// 创建播放历史表
  static const String createTablePlayHistory = '''
    CREATE TABLE IF NOT EXISTS $tablePlayHistory (
      history_id INTEGER PRIMARY KEY AUTOINCREMENT,
      song_id TEXT NOT NULL,
      played_at INTEGER NOT NULL,
      duration INTEGER,
      progress INTEGER,
      device_info TEXT,
      network_type TEXT,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (song_id) REFERENCES $tableSongs (id) ON DELETE CASCADE
    );
  ''';

  /// 创建播放列表表
  static const String createTablePlaylists = '''
    CREATE TABLE IF NOT EXISTS $tablePlaylists (
      playlist_id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      cover_image TEXT,
      is_default INTEGER DEFAULT 0,
      is_system INTEGER DEFAULT 0,
      song_count INTEGER DEFAULT 0,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP
    );
  ''';

  /// 创建播放列表歌曲关联表
  static const String createTablePlaylistSongs = '''
    CREATE TABLE IF NOT EXISTS $tablePlaylistSongs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      playlist_id INTEGER NOT NULL,
      song_id TEXT NOT NULL,
      position INTEGER NOT NULL,
      added_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(playlist_id, song_id),
      FOREIGN KEY (playlist_id) REFERENCES $tablePlaylists (playlist_id) ON DELETE CASCADE,
      FOREIGN KEY (song_id) REFERENCES $tableSongs (id) ON DELETE CASCADE
    );
  ''';

  /// 创建设置表
  static const String createTableSettings = '''
    CREATE TABLE IF NOT EXISTS $tableSettings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL,
      type TEXT DEFAULT 'string',
      description TEXT,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP
    );
  ''';

  /// 创建歌手表
  static const String createTableSingers = '''
    CREATE TABLE IF NOT EXISTS $tableSingers (
      singer_id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      name_pinyin TEXT,
      first_letter TEXT,
      avatar TEXT,
      description TEXT,
      song_count INTEGER DEFAULT 0,
      is_hot INTEGER DEFAULT 0,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP
    );
  ''';

  /// 创建专辑表
  static const String createTableAlbums = '''
    CREATE TABLE IF NOT EXISTS $tableAlbums (
      album_id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      artist_id TEXT,
      cover_image TEXT,
      release_date INTEGER,
      description TEXT,
      song_count INTEGER DEFAULT 0,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (artist_id) REFERENCES $tableSingers (singer_id) ON DELETE SET NULL
    );
  ''';

  /// 创建歌词表
  static const String createTableLyrics = '''
    CREATE TABLE IF NOT EXISTS $tableLyrics (
      lyric_id INTEGER PRIMARY KEY AUTOINCREMENT,
      song_id TEXT NOT NULL,
      content TEXT NOT NULL,
      type TEXT DEFAULT 'lrc',
      language TEXT DEFAULT 'zh',
      is_original INTEGER DEFAULT 0,
      created_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      updated_at INTEGER DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (song_id) REFERENCES $tableSongs (id) ON DELETE CASCADE
    );
  ''';

  // 创建索引语句

  /// 创建歌曲表索引
  static const List<String> createSongsIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_songs_title ON $tableSongs (title);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_artist ON $tableSongs (artist);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_title_pinyin ON $tableSongs (title_pinyin);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_artist_pinyin ON $tableSongs (artist_pinyin);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_first_letters ON $tableSongs (title_first_letter, artist_first_letter);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_favorite ON $tableSongs (is_favorite);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_top ON $tableSongs (is_top);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_added_at ON $tableSongs (added_at);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_last_played ON $tableSongs (last_played_at);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_play_count ON $tableSongs (play_count);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_is_local ON $tableSongs (is_local);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_is_online ON $tableSongs (is_online);''',
    '''CREATE INDEX IF NOT EXISTS idx_songs_album_id ON $tableSongs (album_id);''',
  ];

  /// 创建播放历史表索引
  static const List<String> createHistoryIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_history_song_id ON $tablePlayHistory (song_id);''',
    '''CREATE INDEX IF NOT EXISTS idx_history_played_at ON $tablePlayHistory (played_at);''',
  ];

  /// 创建播放列表表索引
  static const List<String> createPlaylistIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_playlists_name ON $tablePlaylists (name);''',
    '''CREATE INDEX IF NOT EXISTS idx_playlists_is_default ON $tablePlaylists (is_default);''',
    '''CREATE INDEX IF NOT EXISTS idx_playlists_is_system ON $tablePlaylists (is_system);''',
  ];

  /// 创建播放列表歌曲关联表索引
  static const List<String> createPlaylistSongsIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_playlist_songs_playlist_id ON $tablePlaylistSongs (playlist_id);''',
    '''CREATE INDEX IF NOT EXISTS idx_playlist_songs_song_id ON $tablePlaylistSongs (song_id);''',
    '''CREATE INDEX IF NOT EXISTS idx_playlist_songs_position ON $tablePlaylistSongs (position);''',
  ];

  /// 创建歌手表索引
  static const List<String> createSingersIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_singers_name ON $tableSingers (name);''',
    '''CREATE INDEX IF NOT EXISTS idx_singers_name_pinyin ON $tableSingers (name_pinyin);''',
    '''CREATE INDEX IF NOT EXISTS idx_singers_first_letter ON $tableSingers (first_letter);''',
    '''CREATE INDEX IF NOT EXISTS idx_singers_is_hot ON $tableSingers (is_hot);''',
  ];

  /// 创建专辑表索引
  static const List<String> createAlbumsIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_albums_title ON $tableAlbums (title);''',
    '''CREATE INDEX IF NOT EXISTS idx_albums_artist_id ON $tableAlbums (artist_id);''',
    '''CREATE INDEX IF NOT EXISTS idx_albums_release_date ON $tableAlbums (release_date);''',
  ];

  /// 创建歌词表索引
  static const List<String> createLyricsIndexes = [
    '''CREATE INDEX IF NOT EXISTS idx_lyrics_song_id ON $tableLyrics (song_id);''',
    '''CREATE INDEX IF NOT EXISTS idx_lyrics_type ON $tableLyrics (type);''',
    '''CREATE INDEX IF NOT EXISTS idx_lyrics_language ON $tableLyrics (language);''',
  ];

  // 初始数据插入语句

  /// 插入初始同步状态
  static const String insertInitialSyncStatus = '''
    INSERT OR IGNORE INTO $tableSyncStatus (
      sync_id, last_sync_time, status, total_songs, synced_songs
    ) VALUES (
      1, 0, 'never', 0, 0
    );
  ''';

  /// 插入默认播放列表
  static const String insertDefaultPlaylists = '''
    INSERT OR IGNORE INTO $tablePlaylists (
      playlist_id, name, description, is_default, is_system
    ) VALUES
    (1, '我喜欢的音乐', '收藏的喜爱歌曲', 0, 1),
    (2, '最近播放', '最近播放的歌曲', 0, 1),
    (3, '本地音乐', '本地存储的音乐', 1, 1);
  ''';

  /// 插入初始设置
  static const String insertInitialSettings = '''
    INSERT OR IGNORE INTO $tableSettings (key, value, type, description) VALUES
    ('sync_enabled', 'false', 'boolean', '是否启用自动同步'),
    ('sync_url', 'https://api.example.com/ktv/songs', 'string', '同步服务器URL'),
    ('sync_interval', '86400000', 'integer', '自动同步间隔(毫秒)'),
    ('last_sync_time', '0', 'integer', '最后同步时间戳'),
    ('audio_quality', 'high', 'string', '音频质量设置'),
    ('video_quality', 'high', 'string', '视频质量设置'),
    ('download_wifi_only', 'true', 'boolean', '仅在WiFi下下载'),
    ('auto_play_next', 'true', 'boolean', '自动播放下一首'),
    ('show_lyrics', 'true', 'boolean', '显示歌词'),
    ('equalizer_preset', 'normal', 'string', '均衡器预设'),
    ('volume', '80', 'integer', '音量设置'),
    ('play_mode', 'sequence', 'string', '播放模式: sequence, shuffle, repeat_one'),
    ('theme_mode', 'dark', 'string', '主题模式: light, dark, auto'),
    ('language', 'zh_CN', 'string', '应用语言'),
    ('cache_size', '512', 'integer', '缓存大小限制(MB)'),
    ('clear_cache_on_exit', 'false', 'boolean', '退出时清除缓存');
  ''';

  // 所有建表语句
  static const List<String> createTables = [
    createTableSongs,
    createTableSyncStatus,
    createTablePlayHistory,
    createTablePlaylists,
    createTablePlaylistSongs,
    createTableSettings,
    createTableSingers,
    createTableAlbums,
    createTableLyrics,
  ];

  // 所有创建索引语句
  static final List<String> createIndexes = [
    ...createSongsIndexes,
    ...createHistoryIndexes,
    ...createPlaylistIndexes,
    ...createPlaylistSongsIndexes,
    ...createSingersIndexes,
    ...createAlbumsIndexes,
    ...createLyricsIndexes,
  ];

  // 所有初始数据插入语句
  static const List<String> insertInitialData = [
    insertInitialSyncStatus,
    insertDefaultPlaylists,
    insertInitialSettings,
  ];

  // 数据库升级脚本
  static Map<int, List<String>> migrationScripts = {
    1: [
      // 版本1的所有建表和初始数据插入语句
      ...createTables,
      ...createIndexes,
      ...insertInitialData,
    ],
    // 未来版本的升级脚本可以在这里添加
    // 2: [
    //   'ALTER TABLE songs ADD COLUMN new_column TEXT;',
    //   'CREATE INDEX idx_songs_new_column ON songs (new_column);',
    // ],
  };

  /// 获取指定版本的升级脚本
  static List<String> getMigrationScripts(int version) {
    return migrationScripts[version] ?? [];
  }

  /// 获取所有建表脚本
  static List<String> getAllCreateScripts() {
    return [...createTables, ...createIndexes];
  }

  /// 获取所有初始数据插入脚本
  static List<String> getAllInitialDataScripts() {
    return insertInitialData;
  }
}