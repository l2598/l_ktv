/// 房间管理服务
/// 用于处理房间创建、加入和歌单同步逻辑

import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/services/websocket_service.dart';
import 'package:l_ktv/core/services/qr_code_service.dart';

class RoomService {
  static final RoomService _instance = RoomService._privateConstructor();
  factory RoomService() => _instance;
  RoomService._privateConstructor();

  final WebSocketService _websocketService = WebSocketService();
  final QRCodeService _qrCodeService = QRCodeService();
  String? _roomId;
  String? _roomName;
  String? _deviceId;
  String? _serverUrl;
  List<Song> _sharedPlaylist = [];
  Song? _currentSong;
  bool _isPlaying = false;
  final List<Function(List<Song>)> _playlistListeners = [];
  final List<Function(Song?)> _currentSongListeners = [];
  final List<Function(bool)> _playbackStateListeners = [];

  // 创建房间
  Future<Map<String, dynamic>> createRoom({
    required String roomName,
    required String serverUrl,
  }) async {
    try {
      // 生成房间ID和设备ID
      _roomId = _generateRoomId();
      _deviceId = _generateDeviceId();
      _roomName = roomName;
      _serverUrl = serverUrl;

      // 保存房间信息
      await _saveRoomInfo();

      // 生成房间二维码
      final qrCode = await _qrCodeService.generateRoomQRCode(
        roomId: _roomId!,
        roomName: _roomName!,
        serverUrl: _serverUrl!,
      );

      // 连接WebSocket服务器
      await _websocketService.connect(
        serverUrl: _serverUrl!,
        roomId: _roomId!,
        deviceId: _deviceId!,
      );

      // 监听WebSocket消息
      _setupWebSocketListeners();

      return {
        'roomId': _roomId,
        'roomName': _roomName,
        'deviceId': _deviceId,
        'qrCode': qrCode,
        'serverUrl': _serverUrl,
      };
    } catch (e) {
      print('创建房间失败: $e');
      rethrow;
    }
  }

  // 加入房间
  Future<bool> joinRoom({
    required String roomId,
    required String serverUrl,
  }) async {
    try {
      _roomId = roomId;
      _deviceId = _generateDeviceId();
      _serverUrl = serverUrl;

      // 保存房间信息
      await _saveRoomInfo();

      // 连接WebSocket服务器
      final connected = await _websocketService.connect(
        serverUrl: _serverUrl!,
        roomId: _roomId!,
        deviceId: _deviceId!,
      );

      if (connected) {
        // 监听WebSocket消息
        _setupWebSocketListeners();

        // 请求当前歌单
        _requestPlaylist();

        return true;
      }

      return false;
    } catch (e) {
      print('加入房间失败: $e');
      return false;
    }
  }

  // 离开房间
  Future<void> leaveRoom() async {
    try {
      // 断开WebSocket连接
      await _websocketService.disconnect();

      // 清除房间信息
      await _clearRoomInfo();

      // 清除歌单
      _sharedPlaylist.clear();
      _currentSong = null;
      _isPlaying = false;

      // 通知监听器
      _notifyPlaylistListeners();
      _notifyCurrentSongListeners();
      _notifyPlaybackStateListeners();

      _roomId = null;
      _roomName = null;
      _deviceId = null;
      _serverUrl = null;
    } catch (e) {
      print('离开房间失败: $e');
    }
  }

  // 添加歌曲到歌单
  Future<void> addSongToPlaylist(Song song) async {
    try {
      // 添加到本地歌单
      _sharedPlaylist.add(song);

      // 通知监听器
      _notifyPlaylistListeners();

      // 发送歌单更新消息
      _websocketService.sendAddSong(song.toJson());
    } catch (e) {
      print('添加歌曲到歌单失败: $e');
    }
  }

  // 从歌单中删除歌曲
  Future<void> removeSongFromPlaylist(String songId) async {
    try {
      // 从本地歌单中删除
      _sharedPlaylist.removeWhere((song) => song.id == songId);

      // 通知监听器
      _notifyPlaylistListeners();

      // 发送删除歌曲消息
      _websocketService.sendRemoveSong(songId);
    } catch (e) {
      print('从歌单中删除歌曲失败: $e');
    }
  }

  // 置顶歌曲
  Future<void> topSong(String songId) async {
    try {
      // 找到歌曲
      final songIndex = _sharedPlaylist.indexWhere((song) => song.id == songId);
      if (songIndex == -1) return;

      // 移除并添加到列表开头
      final song = _sharedPlaylist.removeAt(songIndex);
      _sharedPlaylist.insert(0, song);

      // 通知监听器
      _notifyPlaylistListeners();

      // 发送歌曲置顶消息
      _websocketService.sendTopSong(songId);
    } catch (e) {
      print('置顶歌曲失败: $e');
    }
  }

  // 设置当前播放歌曲
  Future<void> setCurrentSong(Song song) async {
    try {
      _currentSong = song;

      // 通知监听器
      _notifyCurrentSongListeners();

      // 发送当前播放歌曲更新消息
      _websocketService.sendCurrentSongUpdate(song.toJson());
    } catch (e) {
      print('设置当前播放歌曲失败: $e');
    }
  }

  // 设置播放状态
  Future<void> setPlaybackState(bool isPlaying) async {
    try {
      _isPlaying = isPlaying;

      // 通知监听器
      _notifyPlaybackStateListeners();

      // 发送播放状态更新消息
      _websocketService.sendPlaybackStateUpdate(isPlaying);
    } catch (e) {
      print('设置播放状态失败: $e');
    }
  }

  // 获取共享歌单
  List<Song> getSharedPlaylist() {
    return List.from(_sharedPlaylist);
  }

  // 获取当前播放歌曲
  Song? getCurrentSong() {
    return _currentSong;
  }

  // 获取播放状态
  bool isPlaying() {
    return _isPlaying;
  }

  // 获取房间信息
  Future<Map<String, dynamic>?> getRoomInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roomJson = prefs.getString('room_info');
      if (roomJson != null) {
        return Map<String, dynamic>.from(json.decode(roomJson));
      }
      return null;
    } catch (e) {
      print('获取房间信息失败: $e');
      return null;
    }
  }

  // 检查是否已在房间中
  Future<bool> isInRoom() async {
    final roomInfo = await getRoomInfo();
    return roomInfo != null;
  }

  // 生成房间ID
  String _generateRoomId() {
    final random = Random();
    final numbers = List.generate(6, (_) => random.nextInt(10)).join();
    return numbers;
  }

  // 生成设备ID
  String _generateDeviceId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(10000);
    final data = '$timestamp-$random';
    final digest = sha256.convert(utf8.encode(data));
    return digest.toString().substring(0, 16);
  }

  // 保存房间信息
  Future<void> _saveRoomInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roomInfo = {
        'roomId': _roomId,
        'roomName': _roomName,
        'deviceId': _deviceId,
        'serverUrl': _serverUrl,
        'joinedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString('room_info', json.encode(roomInfo));
    } catch (e) {
      print('保存房间信息失败: $e');
    }
  }

  // 清除房间信息
  Future<void> _clearRoomInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('room_info');
    } catch (e) {
      print('清除房间信息失败: $e');
    }
  }

  // 设置WebSocket监听器
  void _setupWebSocketListeners() {
    _websocketService.addMessageListener((message) {
      _handleWebSocketMessage(message);
    });
  }

  // 处理WebSocket消息
  void _handleWebSocketMessage(Map<String, dynamic> message) {
    final type = message['type'];
    
    switch (type) {
      case 'playlist_update':
        _handlePlaylistUpdate(message);
        break;
      case 'add_song':
        _handleAddSong(message);
        break;
      case 'remove_song':
        _handleRemoveSong(message);
        break;
      case 'top_song':
        _handleTopSong(message);
        break;
      case 'current_song_update':
        _handleCurrentSongUpdate(message);
        break;
      case 'playback_state_update':
        _handlePlaybackStateUpdate(message);
        break;
      case 'playlist_request':
        _handlePlaylistRequest(message);
        break;
      case 'user_joined':
        _handleUserJoined(message);
        break;
      case 'user_left':
        _handleUserLeft(message);
        break;
    }
  }

  // 处理歌单更新消息
  void _handlePlaylistUpdate(Map<String, dynamic> message) {
    try {
      final playlistJson = message['playlist'] as List;
      _sharedPlaylist = playlistJson.map((song) => Song.fromJson(song)).toList();
      _notifyPlaylistListeners();
    } catch (e) {
      print('处理歌单更新消息失败: $e');
    }
  }

  // 处理添加歌曲消息
  void _handleAddSong(Map<String, dynamic> message) {
    try {
      final songJson = message['song'];
      final song = Song.fromJson(songJson);
      _sharedPlaylist.add(song);
      _notifyPlaylistListeners();
    } catch (e) {
      print('处理添加歌曲消息失败: $e');
    }
  }

  // 处理删除歌曲消息
  void _handleRemoveSong(Map<String, dynamic> message) {
    try {
      final songId = message['songId'];
      _sharedPlaylist.removeWhere((song) => song.id == songId);
      _notifyPlaylistListeners();
    } catch (e) {
      print('处理删除歌曲消息失败: $e');
    }
  }

  // 处理歌曲置顶消息
  void _handleTopSong(Map<String, dynamic> message) {
    try {
      final songId = message['songId'];
      final songIndex = _sharedPlaylist.indexWhere((song) => song.id == songId);
      if (songIndex != -1) {
        final song = _sharedPlaylist.removeAt(songIndex);
        _sharedPlaylist.insert(0, song);
        _notifyPlaylistListeners();
      }
    } catch (e) {
      print('处理歌曲置顶消息失败: $e');
    }
  }

  // 处理当前播放歌曲更新消息
  void _handleCurrentSongUpdate(Map<String, dynamic> message) {
    try {
      final songJson = message['song'];
      _currentSong = Song.fromJson(songJson);
      _notifyCurrentSongListeners();
    } catch (e) {
      print('处理当前播放歌曲更新消息失败: $e');
    }
  }

  // 处理播放状态更新消息
  void _handlePlaybackStateUpdate(Map<String, dynamic> message) {
    try {
      _isPlaying = message['isPlaying'];
      _notifyPlaybackStateListeners();
    } catch (e) {
      print('处理播放状态更新消息失败: $e');
    }
  }

  // 处理歌单请求消息
  void _handlePlaylistRequest(Map<String, dynamic> message) {
    try {
      // 发送当前歌单
      _websocketService.sendPlaylistUpdate(
        _sharedPlaylist.map((song) => song.toJson()).toList(),
      );
    } catch (e) {
      print('处理歌单请求消息失败: $e');
    }
  }

  // 处理用户加入消息
  void _handleUserJoined(Map<String, dynamic> message) {
    print('用户加入房间: ${message['deviceId']}');
  }

  // 处理用户离开消息
  void _handleUserLeft(Map<String, dynamic> message) {
    print('用户离开房间: ${message['deviceId']}');
  }

  // 请求当前歌单
  void _requestPlaylist() {
    _websocketService.sendMessage({
      'type': 'playlist_request',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 添加歌单监听器
  void addPlaylistListener(Function(List<Song>) listener) {
    _playlistListeners.add(listener);
    // 立即通知当前歌单
    listener(_sharedPlaylist);
  }

  // 移除歌单监听器
  void removePlaylistListener(Function(List<Song>) listener) {
    _playlistListeners.remove(listener);
  }

  // 添加当前播放歌曲监听器
  void addCurrentSongListener(Function(Song?) listener) {
    _currentSongListeners.add(listener);
    // 立即通知当前播放歌曲
    listener(_currentSong);
  }

  // 移除当前播放歌曲监听器
  void removeCurrentSongListener(Function(Song?) listener) {
    _currentSongListeners.remove(listener);
  }

  // 添加播放状态监听器
  void addPlaybackStateListener(Function(bool) listener) {
    _playbackStateListeners.add(listener);
    // 立即通知当前播放状态
    listener(_isPlaying);
  }

  // 移除播放状态监听器
  void removePlaybackStateListener(Function(bool) listener) {
    _playbackStateListeners.remove(listener);
  }

  // 通知歌单监听器
  void _notifyPlaylistListeners() {
    for (final listener in _playlistListeners) {
      try {
        listener(_sharedPlaylist);
      } catch (e) {
        print('通知歌单监听器失败: $e');
      }
    }
  }

  // 通知当前播放歌曲监听器
  void _notifyCurrentSongListeners() {
    for (final listener in _currentSongListeners) {
      try {
        listener(_currentSong);
      } catch (e) {
        print('通知当前播放歌曲监听器失败: $e');
      }
    }
  }

  // 通知播放状态监听器
  void _notifyPlaybackStateListeners() {
    for (final listener in _playbackStateListeners) {
      try {
        listener(_isPlaying);
      } catch (e) {
        print('通知播放状态监听器失败: $e');
      }
    }
  }
}