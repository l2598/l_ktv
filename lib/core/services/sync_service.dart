import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:l_ktv/core/services/database_service.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncService {
  static const String syncUrlKey = 'ktv_sync_url';
  static const String lastSyncTimeKey = 'ktv_last_sync_time';
  static const String syncEnabledKey = 'ktv_sync_enabled';

  final DatabaseService _databaseService = DatabaseService();

  // 获取默认同步服务器URL
  String getDefaultSyncUrl() {
    // 在实际应用中，这里应该返回真实的API地址
    return 'https://api.example.com/ktv/songs';
  }

  // 保存同步服务器URL
  Future<void> saveSyncUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(syncUrlKey, url);
  }

  // 获取保存的同步服务器URL
  Future<String> getSyncUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(syncUrlKey) ?? getDefaultSyncUrl();
  }

  // 保存最后同步时间
  Future<void> saveLastSyncTime(int timestamp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(lastSyncTimeKey, timestamp);
  }

  // 获取最后同步时间
  Future<int> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(lastSyncTimeKey) ?? 0;
  }

  // 启用或禁用自动同步
  Future<void> setSyncEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(syncEnabledKey, enabled);
  }

  // 检查是否启用了自动同步
  Future<bool> isSyncEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(syncEnabledKey) ?? false;
  }

  // 从远程服务器同步歌曲到本地数据库
  Future<Map<String, dynamic>> syncSongs({
    required Function(int, int) onProgress,
    String? customUrl,
  }) async {
    try {
      // 获取同步服务器URL
      final syncUrl = customUrl ?? await getSyncUrl();
      
      // 使用数据库服务进行同步
      final result = await _databaseService.syncSongsFromRemote(
        syncUrl: syncUrl,
        onProgress: onProgress,
      );

      if (result['status'] == 'success') {
        // 保存最后同步时间
        await saveLastSyncTime(DateTime.now().millisecondsSinceEpoch);
      }

      return result;
    } catch (e) {
      return {
        'status': 'error',
        'message': '同步失败: $e',
      };
    }
  }

  // 获取远程歌曲列表（用于测试或预览）
  Future<List<LocalSong>> getRemoteSongsPreview({String? customUrl}) async {
    try {
      // 获取同步服务器URL
      final syncUrl = customUrl ?? await getSyncUrl();
      
      // 发送请求获取歌曲列表
      final response = await http.get(Uri.parse(syncUrl));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> songList = data['songs'] ?? [];
        
        // 转换为LocalSong对象
        return songList.map((songData) {
          return LocalSong.fromJson(songData as Map<String, dynamic>);
        }).toList();
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('获取远程歌曲列表失败: $e');
    }
  }

  // 生成模拟的远程歌曲数据（用于测试）
  List<LocalSong> generateMockRemoteSongs() {
    return [
      LocalSong(
        id: 'remote_1',
        title: '海阔天空',
        artist: 'Beyond',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://api.example.com/ktv/audio/1.mp3',
        videoUrl: 'https://api.example.com/ktv/video/1.mp4',
        duration: const Duration(minutes: 5, seconds: 26),
      ),
      LocalSong(
        id: 'remote_2',
        title: '青花瓷',
        artist: '周杰伦',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://api.example.com/ktv/audio/2.mp3',
        videoUrl: 'https://api.example.com/ktv/video/2.mp4',
        duration: const Duration(minutes: 3, seconds: 59),
      ),
      LocalSong(
        id: 'remote_3',
        title: '光年之外',
        artist: '邓紫棋',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://api.example.com/ktv/audio/3.mp3',
        videoUrl: 'https://api.example.com/ktv/video/3.mp4',
        duration: const Duration(minutes: 4, seconds: 12),
      ),
      LocalSong(
        id: 'remote_4',
        title: '起风了',
        artist: '买辣椒也用券',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://api.example.com/ktv/audio/4.mp3',
        videoUrl: 'https://api.example.com/ktv/video/4.mp4',
        duration: const Duration(minutes: 5, seconds: 23),
      ),
      LocalSong(
        id: 'remote_5',
        title: '演员',
        artist: '薛之谦',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://api.example.com/ktv/audio/5.mp3',
        videoUrl: 'https://api.example.com/ktv/video/5.mp4',
        duration: const Duration(minutes: 4, seconds: 21),
      ),
    ];
  }

  // 模拟同步过程（用于演示）
  Future<Map<String, dynamic>> mockSyncProcess({
    required Function(int, int) onProgress,
  }) async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      // 获取模拟的远程歌曲
      final remoteSongs = generateMockRemoteSongs();
      final totalSongs = remoteSongs.length;
      
      // 模拟同步进度
      int syncedCount = 0;
      
      for (final song in remoteSongs) {
        // 插入到本地数据库
        await _databaseService.insertOrUpdateSong(song);
        syncedCount++;
        
        // 回调进度duration
        onProgress(syncedCount, totalSongs);
        
        // 模拟网络延迟
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // 保存最后同步时间
      await saveLastSyncTime(DateTime.now().millisecondsSinceEpoch);

      return {
        'status': 'success',
        'message': '同步完成',
        'totalSongs': totalSongs,
        'syncedSongs': syncedCount,
        'syncTime': DateTime.now().millisecondsSinceEpoch - startTime,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': '同步失败: $e',
      };
    }
  }
}