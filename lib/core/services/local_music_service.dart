import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/utils/pinyin_utils.dart';

class LocalMusicService {
  static const String _cacheFileName = 'local_songs_cache.json';
  static const List<String> _supportedExtensions = ['.mp4', '.mkv', '.avi', '.mov'];

  final List<LocalSong> _songs = [];
  final StreamController<List<LocalSong>> _songsController =
      StreamController<List<LocalSong>>.broadcast();
  final StreamController<double> _scanProgressController =
      StreamController<double>.broadcast();

  Stream<List<LocalSong>> get songsStream => _songsController.stream;
  Stream<double> get scanProgressStream => _scanProgressController.stream;
  List<LocalSong> get songs => List.unmodifiable(_songs);

  Future<void> initialize() async {
    try {
      // 尝试从缓存加载
      await _loadFromCache();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to load cache: $e');
      }
    }
  }

  Future<void> scanLocalFiles() async {
    _songs.clear();
    _scanProgressController.add(0.0);

    try {
      final List<Directory> directories = [];

      // 获取外部存储目录
      if (Platform.isAndroid) {
        final externalStorage = await getExternalStorageDirectory();
        if (externalStorage != null) {
          directories.add(externalStorage);
        }
      }

      // 获取应用文档目录
      final appDocDir = await getApplicationDocumentsDirectory();
      directories.add(appDocDir);

      // 获取临时目录
      final tempDir = await getTemporaryDirectory();
      directories.add(tempDir);

      // 扫描所有目录
      int totalFiles = 0;
      int processedFiles = 0;

      // 首先计算总文件数以用于进度显示
      for (var dir in directories) {
        totalFiles += await _countMediaFiles(dir);
      }

      // 然后扫描文件
      for (var dir in directories) {
        await _scanDirectory(dir, (file) {
          processedFiles++;
          final progress = totalFiles > 0 ? processedFiles / totalFiles : 0.0;
          _scanProgressController.add(progress);
        });
      }

      // 按歌名排序
      _songs.sort((a, b) => a.title.compareTo(b.title));

      // 保存到缓存
      await _saveToCache();

      // 通知监听器
      _songsController.add(_songs);
      _scanProgressController.add(1.0);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error scanning files: $e');
      }
      _scanProgressController.addError(e);
    }
  }

  Future<int> _countMediaFiles(Directory directory) async {
    int count = 0;
    try {
      final List<FileSystemEntity> entities = directory.listSync(recursive: false);

      for (var entity in entities) {
        if (entity is Directory) {
          count += await _countMediaFiles(entity);
        } else if (entity is File) {
          final extension = entity.path.toLowerCase();
          if (_supportedExtensions.any(extension.endsWith)) {
            count++;
          }
        }
      }
    } catch (e) {
      // 忽略权限错误
      if (kDebugMode) {
        debugPrint('Error counting files in ${directory.path}: $e');
      }
    }
    return count;
  }

  Future<void> _scanDirectory(Directory directory, Function(File) onFileFound) async {
    try {
      final List<FileSystemEntity> entities = directory.listSync(recursive: false);

      for (var entity in entities) {
        if (entity is Directory) {
          await _scanDirectory(entity, onFileFound);
        } else if (entity is File) {
          final extension = entity.path.toLowerCase();
          if (_supportedExtensions.any(extension.endsWith)) {
            await _processMediaFile(entity);
            onFileFound(entity);
          }
        }
      }
    } catch (e) {
      // 忽略权限错误
      if (kDebugMode) {
        debugPrint('Error scanning directory ${directory.path}: $e');
      }
    }
  }

  Future<void> _processMediaFile(File file) async {
    try {
      final fileName = file.uri.pathSegments.last;
      final fileInfo = _parseFileName(fileName);

      final song = LocalSong(
        id: file.path,
        title: fileInfo['title'] ?? fileName,
        artist: fileInfo['artist'] ?? '未知歌手',
        filePath: file.path,
        titlePinyin: PinyinUtils.getPinyin(fileInfo['title'] ?? fileName),
        artistPinyin: PinyinUtils.getPinyin(fileInfo['artist'] ?? '未知歌手'),
        titleFirstLetter: PinyinUtils.getFirstLetter(fileInfo['title'] ?? fileName),
        artistFirstLetter: PinyinUtils.getFirstLetter(fileInfo['artist'] ?? '未知歌手'),
        fileType: FileSystemEntityType.file,
        lastModified: await file.lastModified(),
        duration: Duration.zero, // 默认时长，后续可以通过媒体解析获取实际时长
      );

      _songs.add(song);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error processing file ${file.path}: $e');
      }
    }
  }

  Map<String, String> _parseFileName(String fileName) {
    // 移除文件扩展名
    final nameWithoutExt = fileName.substring(0, fileName.lastIndexOf('.'));

    // 尝试解析 "歌手 - 歌曲名" 格式
    final hyphenIndex = nameWithoutExt.indexOf(' - ');
    if (hyphenIndex != -1) {
      final artist = nameWithoutExt.substring(0, hyphenIndex).trim();
      final title = nameWithoutExt.substring(hyphenIndex + 3).trim();
      return {'artist': artist, 'title': title};
    }

    // 尝试解析 "歌曲名 - 歌手" 格式
    final altHyphenIndex = nameWithoutExt.lastIndexOf(' - ');
    if (altHyphenIndex != -1) {
      final title = nameWithoutExt.substring(0, altHyphenIndex).trim();
      final artist = nameWithoutExt.substring(altHyphenIndex + 3).trim();
      return {'artist': artist, 'title': title};
    }

    // 尝试解析 "歌手 - 歌曲名" 格式（中文破折号）
    final chineseHyphenIndex = nameWithoutExt.indexOf(' - ');
    if (chineseHyphenIndex != -1) {
      final artist = nameWithoutExt.substring(0, chineseHyphenIndex).trim();
      final title = nameWithoutExt.substring(chineseHyphenIndex + 3).trim();
      return {'artist': artist, 'title': title};
    }

    // 如果没有找到分隔符，将整个名称作为歌曲名
    return {'title': nameWithoutExt, 'artist': '未知歌手'};
  }

  Future<void> _saveToCache() async {
    try {
      final cacheFile = await _getCacheFile();
      final songsJson = _songs.map((song) => song.toJson()).toList();
      await cacheFile.writeAsString(json.encode(songsJson));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to save cache: $e');
      }
    }
  }

  Future<void> _loadFromCache() async {
    try {
      final cacheFile = await _getCacheFile();
      if (await cacheFile.exists()) {
        final content = await cacheFile.readAsString();
        final List<dynamic> songsJson = json.decode(content);
        _songs.clear();
        _songs.addAll(songsJson.map((json) => LocalSong.fromJson(json)));
        _songsController.add(_songs);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to load cache: $e');
      }
      rethrow;
    }
  }

  Future<File> _getCacheFile() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    return File('${appDocDir.path}/$_cacheFileName');
  }

  List<LocalSong> searchSongs(String query) {
    if (query.isEmpty) return _songs;

    final lowercaseQuery = query.toLowerCase();
    return _songs.where((song) {
      // 搜索歌名
      if (song.title.toLowerCase().contains(lowercaseQuery)) return true;
      
      // 搜索歌手
      if (song.artist.toLowerCase().contains(lowercaseQuery)) return true;
      
      // 搜索拼音
      if (song.titlePinyin?.toLowerCase().contains(lowercaseQuery) ?? false) return true;
      if (song.artistPinyin?.toLowerCase().contains(lowercaseQuery) ?? false) return true;
      
      // 搜索首字母
      if (song.titleFirstLetter?.toLowerCase().contains(lowercaseQuery) ?? false) return true;
      if (song.artistFirstLetter?.toLowerCase().contains(lowercaseQuery) ?? false) return true;
      
      return false;
    }).toList();
  }

  List<LocalSong> getSongsByFirstLetter(String letter) {
    if (letter.isEmpty) return _songs;
    
    final uppercaseLetter = letter.toUpperCase();
    return _songs.where((song) {
      return true;//song.titleFirstLetter.startsWith(uppercaseLetter) ||             song.artistFirstLetter.startsWith(uppercaseLetter);
    }).toList();
  }

  void dispose() {
    _songsController.close();
    _scanProgressController.close();
  }
}