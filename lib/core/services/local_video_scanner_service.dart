/// 本地视频扫描服务
/// 用于扫描本地磁盘上指定目录的视频文件

import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:l_ktv/models/song.dart';

class LocalVideoScannerService {
  static final LocalVideoScannerService _instance = 
      LocalVideoScannerService._privateConstructor();
  factory LocalVideoScannerService() => _instance;
  LocalVideoScannerService._privateConstructor();

  // 支持的视频文件扩展名
  final List<String> _supportedVideoExtensions = [
    '.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm'
  ];

  // 扫描指定目录下的视频文件
  Future<List<Song>> scanDirectory(String directoryPath) async {
    final List<Song> videoSongs = [];
    final Directory directory = Directory(directoryPath);
    
    try {
      // 检查目录是否存在
      if (!await directory.exists()) {
        throw Exception('目录不存在: $directoryPath');
      }
      
      // 扫描目录
      final List<FileSystemEntity> entities = await directory.list(recursive: true).toList();
      
      // 处理扫描结果
      for (final entity in entities) {
        if (entity is File) {
          final String filePath = entity.path;
          final String extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
          
          // 检查是否为支持的视频文件
          if (_supportedVideoExtensions.contains(extension)) {
            // 从文件名提取歌曲信息
            final String fileName = filePath.split(Platform.pathSeparator).last;
            final String songName = fileName.substring(0, fileName.lastIndexOf('.'));
            
            // 创建Song对象
            final Song song = Song(
              id: 'local_${DateTime.now().millisecondsSinceEpoch}_${videoSongs.length}',
              title: songName,
              artist: '本地视频',
              albumCover: '', // 本地视频没有专辑封面
              audioUrl: '', // 本地视频没有音频URL
              videoUrl: filePath, // 视频文件路径
              duration: const Duration(seconds: 0), // 初始时长为0，后续可以通过视频播放器获取
              isFavorite: false,
              isTop: false,
            );
            
            videoSongs.add(song);
          }
        }
      }
      
      print('扫描完成，找到 ${videoSongs.length} 个视频文件');
      return videoSongs;
    } catch (e) {
      print('扫描目录失败: $e');
      return [];
    }
  }

  // 扫描默认视频目录
  Future<List<Song>> scanDefaultVideoDirectory() async {
    try {
      Directory? directory;
      
      if (Platform.isAndroid) {
        // Android默认视频目录
        directory = Directory('/storage/emulated/0/Movies');
      } else if (Platform.isIOS) {
        // iOS默认文档目录
        directory = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows) {
        // Windows默认视频目录
        directory = Directory('${Platform.environment['USERPROFILE']}\\Videos');
      } else if (Platform.isMacOS) {
        // macOS默认视频目录
        directory = Directory('${Platform.environment['HOME']}/Movies');
      } else if (Platform.isLinux) {
        // Linux默认视频目录
        directory = Directory('${Platform.environment['HOME']}/Videos');
      }
      
      if (directory != null && await directory.exists()) {
        return await scanDirectory(directory.path);
      } else {
        throw Exception('无法访问默认视频目录');
      }
    } catch (e) {
      print('扫描默认视频目录失败: $e');
      return [];
    }
  }

  // 选择目录并扫描
  Future<List<Song>> selectDirectoryAndScan() async {
    // 在实际应用中，这里应该使用文件选择器让用户选择目录
    // 由于我们在模拟环境中，所以这里直接扫描默认目录
    return await scanDefaultVideoDirectory();
  }

  // 获取视频文件的时长（需要使用视频播放器库）
  Future<Duration> getVideoDuration(String videoPath) async {
    // 在实际应用中，这里应该使用视频播放器库获取视频时长
    // 由于我们在模拟环境中，所以这里返回一个模拟的时长
    return const Duration(minutes: 3, seconds: 30);
  }

  // 检查文件是否为视频文件
  bool isVideoFile(String filePath) {
    final String extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
    return _supportedVideoExtensions.contains(extension);
  }

  // 获取支持的视频文件扩展名列表
  List<String> getSupportedVideoExtensions() {
    return List.from(_supportedVideoExtensions);
  }

  // 递归扫描目录（带进度回调）
  Future<List<Song>> scanDirectoryWithProgress(
    String directoryPath,
    void Function(double progress) onProgress,
  ) async {
    final List<Song> videoSongs = [];
    final Directory directory = Directory(directoryPath);
    
    try {
      if (!await directory.exists()) {
        throw Exception('目录不存在: $directoryPath');
      }
      
      // 首先计算总文件数
      int totalFiles = 0;
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) {
          totalFiles++;
        }
      }
      
      int processedFiles = 0;
      
      // 再次扫描并处理文件
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) {
          processedFiles++;
          
          // 计算进度并回调
          final double progress = totalFiles > 0 ? processedFiles / totalFiles : 0;
          onProgress(progress);
          
          final String filePath = entity.path;
          final String extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
          
          if (_supportedVideoExtensions.contains(extension)) {
            final String fileName = filePath.split(Platform.pathSeparator).last;
            final String songName = fileName.substring(0, fileName.lastIndexOf('.'));
            
            final Song song = Song(
              id: 'local_${DateTime.now().millisecondsSinceEpoch}_${videoSongs.length}',
              title: songName,
              artist: '本地视频',
              albumCover: '',
              audioUrl: '',
              videoUrl: filePath,
              duration: const Duration(seconds: 0),
              isFavorite: false,
              isTop: false,
            );
            
            videoSongs.add(song);
          }
        }
      }
      
      // 完成时进度为1.0
      onProgress(1.0);
      
      print('扫描完成，找到 ${videoSongs.length} 个视频文件');
      return videoSongs;
    } catch (e) {
      print('扫描目录失败: $e');
      onProgress(0.0); // 出错时进度重置为0
      return [];
    }
  }
}