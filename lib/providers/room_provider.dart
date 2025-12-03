/// 房间状态管理
/// 用于在应用中共享房间状态和歌单同步

import 'package:flutter/foundation.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/services/room_service.dart';

class RoomProvider extends ChangeNotifier {
  final RoomService _roomService = RoomService();
  
  bool _isInRoom = false;
  String? _roomId;
  String? _roomName;
  String? _deviceId;
  String? _serverUrl;
  List<Song> _sharedPlaylist = [];
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isConnecting = false;
  Uint8List? _roomQRCode;

  // 状态获取方法
  bool get isInRoom => _isInRoom;
  String? get roomId => _roomId;
  String? get roomName => _roomName;
  String? get deviceId => _deviceId;
  String? get serverUrl => _serverUrl;
  List<Song> get sharedPlaylist => _sharedPlaylist;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isConnecting => _isConnecting;
  Uint8List? get roomQRCode => _roomQRCode;

  // 初始化房间状态
  Future<void> initialize() async {
    try {
      // 检查是否已在房间中
      _isInRoom = await _roomService.isInRoom();
      
      if (_isInRoom) {
        // 获取房间信息
        final roomInfo = await _roomService.getRoomInfo();
        if (roomInfo != null) {
          _roomId = roomInfo['roomId'];
          _roomName = roomInfo['roomName'];
          _deviceId = roomInfo['deviceId'];
          _serverUrl = roomInfo['serverUrl'];
          
          // 重新连接WebSocket
          await _roomService.joinRoom(
            roomId: _roomId!,
            serverUrl: _serverUrl!,
          );
          
          // 设置监听器
          _setupListeners();
        }
      }
      
      notifyListeners();
    } catch (e, stackTrace) {
      // 初始化房间状态失败，保持默认状态
      _isInRoom = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('初始化房间状态失败: $e');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  // 创建房间
  Future<bool> createRoom({
    required String roomName,
    required String serverUrl,
  }) async {
    try {
      _isConnecting = true;
      notifyListeners();
      
      final result = await _roomService.createRoom(
        roomName: roomName,
        serverUrl: serverUrl,
      );
      
      _isInRoom = true;
      _roomId = result['roomId'];
      _roomName = result['roomName'];
      _deviceId = result['deviceId'];
      _serverUrl = result['serverUrl'];
      _roomQRCode = result['qrCode'];
      
      // 设置监听器
      _setupListeners();
      
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('创建房间失败: $e');
      }
      _isConnecting = false;
      notifyListeners();
      return false;
    }
  }

  // 加入房间
  Future<bool> joinRoom({
    required String roomId,
    required String serverUrl,
  }) async {
    try {
      _isConnecting = true;
      notifyListeners();
      
      final success = await _roomService.joinRoom(
        roomId: roomId,
        serverUrl: serverUrl,
      );
      
      if (success) {
        _isInRoom = true;
        _roomId = roomId;
        _serverUrl = serverUrl;
        
        // 获取房间信息
        final roomInfo = await _roomService.getRoomInfo();
        if (roomInfo != null) {
          _deviceId = roomInfo['deviceId'];
        }
        
        // 设置监听器
        _setupListeners();
        
        notifyListeners();
      }
      
      _isConnecting = false;
      notifyListeners();
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('加入房间失败: $e');
      }
      _isConnecting = false;
      notifyListeners();
      return false;
    }
  }

  // 离开房间
  Future<void> leaveRoom() async {
    try {
      await _roomService.leaveRoom();
      
      _isInRoom = false;
      _roomId = null;
      _roomName = null;
      _deviceId = null;
      _serverUrl = null;
      _sharedPlaylist = [];
      _currentSong = null;
      _isPlaying = false;
      _roomQRCode = null;
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('离开房间失败: $e');
      }
    }
  }

  // 添加歌曲到歌单
  Future<void> addSongToPlaylist(Song song) async {
    await _roomService.addSongToPlaylist(song);
  }

  // 从歌单中删除歌曲
  Future<void> removeSongFromPlaylist(String songId) async {
    await _roomService.removeSongFromPlaylist(songId);
  }

  // 置顶歌曲
  Future<void> topSong(String songId) async {
    await _roomService.topSong(songId);
  }

  // 设置当前播放歌曲
  Future<void> setCurrentSong(Song song) async {
    await _roomService.setCurrentSong(song);
  }

  // 设置播放状态
  Future<void> setPlaybackState(bool isPlaying) async {
    await _roomService.setPlaybackState(isPlaying);
  }

  // 刷新房间二维码
  Future<void> refreshRoomQRCode() async {
    if (_roomId != null && _roomName != null && _serverUrl != null) {
      // 重新创建房间以获取新的二维码
      final result = await _roomService.createRoom(
        roomName: _roomName!,
        serverUrl: _serverUrl!,
      );
      _roomQRCode = result['qrCode'];
      notifyListeners();
    }
  }

  // 设置监听器
  void _setupListeners() {
    // 监听歌单变化
    _roomService.addPlaylistListener((playlist) {
      _sharedPlaylist = playlist;
      notifyListeners();
    });
    
    // 监听当前播放歌曲变化
    _roomService.addCurrentSongListener((song) {
      _currentSong = song;
      notifyListeners();
    });
    
    // 监听播放状态变化
    _roomService.addPlaybackStateListener((isPlaying) {
      _isPlaying = isPlaying;
      notifyListeners();
    });
  }
}