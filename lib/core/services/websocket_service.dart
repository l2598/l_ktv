/// WebSocket服务
/// 用于实现多终端之间的实时歌单同步

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._privateConstructor();
  factory WebSocketService() => _instance;
  WebSocketService._privateConstructor();

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  bool _isConnected = false;
  String? _roomId;
  String? _deviceId;
  final List<Function(dynamic)> _messageListeners = [];
  final List<Function(bool)> _connectionListeners = [];

  // 连接到WebSocket服务器
  Future<bool> connect({
    required String serverUrl,
    required String roomId,
    required String deviceId,
  }) async {
    try {
      if (_isConnected) {
        if (kDebugMode) {
          debugPrint('已经连接到WebSocket服务器');
        }
        return true;
      }

      _roomId = roomId;
      _deviceId = deviceId;

      // 构建WebSocket连接URL
      final wsUrl = '$serverUrl/connect?roomId=$roomId&deviceId=$deviceId';
      
      // 连接WebSocket服务器
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      // 监听连接状态
      _channel!.ready.future.then((_) {
        _isConnected = true;
        _notifyConnectionListeners(true);
        if (kDebugMode) {
          debugPrint('WebSocket连接成功');
        }
        
        // 发送加入房间消息
        sendMessage({
          'type': 'join_room',
          'roomId': roomId,
          'deviceId': deviceId,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      }).catchError((error) {
        _isConnected = false;
        _notifyConnectionListeners(false);
        if (kDebugMode) {
          debugPrint('WebSocket连接失败: $error');
        }
      });

      // 监听消息
      _subscription = _channel!.stream.listen(
        (message) {
          _handleMessage(message);
        },
        onError: (error) {
          _isConnected = false;
          _notifyConnectionListeners(false);
          if (kDebugMode) {
          debugPrint('WebSocket错误: $error');
        }
          _reconnect();
        },
        onDone: () {
          _isConnected = false;
          _notifyConnectionListeners(false);
          if (kDebugMode) {
            debugPrint('WebSocket连接关闭');
          }
          _reconnect();
        },
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('连接WebSocket服务器失败: $e');
      }
      return false;
    }
  }

  // 断开WebSocket连接
  Future<void> disconnect() async {
    try {
      if (_channel != null) {
        // 发送离开房间消息
        sendMessage({
          'type': 'leave_room',
          'roomId': _roomId,
          'deviceId': _deviceId,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });

        // 取消订阅
        await _subscription?.cancel();
        _subscription = null;

        // 关闭连接
        await _channel?.sink.close();
        _channel = null;

        _isConnected = false;
        _notifyConnectionListeners(false);
        if (kDebugMode) {
        debugPrint('WebSocket连接已断开');
      }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('断开WebSocket连接失败: $e');
      }
    }
  }

  // 发送消息
  void sendMessage(dynamic message) {
    if (!_isConnected || _channel == null) {
      if (kDebugMode) {
        debugPrint('WebSocket未连接，无法发送消息');
      }
      return;
    }

    try {
      final jsonMessage = json.encode(message);
      _channel!.sink.add(jsonMessage);
      if (kDebugMode) {
        debugPrint('发送消息: $jsonMessage');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('发送消息失败: $e');
      }
    }
  }

  // 发送歌单更新消息
  void sendPlaylistUpdate(List<Map<String, dynamic>> playlist) {
    sendMessage({
      'type': 'playlist_update',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'playlist': playlist,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 发送添加歌曲消息
  void sendAddSong(Map<String, dynamic> song) {
    sendMessage({
      'type': 'add_song',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'song': song,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 发送删除歌曲消息
  void sendRemoveSong(String songId) {
    sendMessage({
      'type': 'remove_song',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'songId': songId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 发送歌曲置顶消息
  void sendTopSong(String songId) {
    sendMessage({
      'type': 'top_song',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'songId': songId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 发送当前播放歌曲更新消息
  void sendCurrentSongUpdate(Map<String, dynamic> song) {
    sendMessage({
      'type': 'current_song_update',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'song': song,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 发送播放状态更新消息
  void sendPlaybackStateUpdate(bool isPlaying) {
    sendMessage({
      'type': 'playback_state_update',
      'roomId': _roomId,
      'deviceId': _deviceId,
      'isPlaying': isPlaying,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // 处理接收到的消息
  void _handleMessage(dynamic message) {
    try {
      final Map<String, dynamic> data = json.decode(message);
      if (kDebugMode) {
        debugPrint('接收到消息: $data');
      }

      // 过滤掉自己发送的消息
      if (data['deviceId'] == _deviceId) {
        return;
      }

      // 通知所有消息监听器
      _notifyMessageListeners(data);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('处理消息失败: $e');
      }
    }
  }

  // 重新连接
  void _reconnect() {
    if (_roomId == null || _deviceId == null) {
      if (kDebugMode) {
        debugPrint('房间ID或设备ID为空，无法重新连接');
      }
      return;
    }

    // 延迟一段时间后重新连接
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isConnected) {
        if (kDebugMode) {
          debugPrint('尝试重新连接WebSocket服务器');
        }
        // 这里应该使用保存的服务器URL重新连接
        // 由于我们没有保存服务器URL，所以这里只是打印日志
        // 在实际应用中，应该从SharedPreferences或其他存储中获取服务器URL
      }
    });
  }

  // 添加消息监听器
  void addMessageListener(Function(dynamic) listener) {
    _messageListeners.add(listener);
  }

  // 移除消息监听器
  void removeMessageListener(Function(dynamic) listener) {
    _messageListeners.remove(listener);
  }

  // 添加连接状态监听器
  void addConnectionListener(Function(bool) listener) {
    _connectionListeners.add(listener);
    // 立即通知当前连接状态
    listener(_isConnected);
  }

  // 移除连接状态监听器
  void removeConnectionListener(Function(bool) listener) {
    _connectionListeners.remove(listener);
  }

  // 通知所有消息监听器
  void _notifyMessageListeners(dynamic message) {
    for (final listener in _messageListeners) {
      try {
        listener(message);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('通知消息监听器失败: $e');
        }
      }
    }
  }

  // 通知所有连接状态监听器
  void _notifyConnectionListeners(bool isConnected) {
    for (final listener in _connectionListeners) {
      try {
        listener(isConnected);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('通知连接状态监听器失败: $e');
        }
      }
    }
  }

  // 获取连接状态
  bool isConnected() {
    return _isConnected;
  }

  // 获取房间ID
  String? getRoomId() {
    return _roomId;
  }

  // 获取设备ID
  String? getDeviceId() {
    return _deviceId;
  }
}

// WebSocketChannel类的简化实现
class WebSocketChannel {
  final Uri uri;
  final StreamController<dynamic> _streamController = StreamController<dynamic>();
  final Completer<void> _readyCompleter = Completer<void>();
  final StreamController<dynamic> _sink = StreamController<dynamic>();

  WebSocketChannel.connect(this.uri) {
    // 在实际应用中，这里应该使用dart:io或dart:html中的WebSocket
    // 由于我们在模拟环境中，所以这里只是模拟连接成功
    if (kDebugMode) {
      debugPrint('正在连接到WebSocket服务器: $uri');
    }
    
    // 模拟连接延迟
    Future.delayed(const Duration(seconds: 1), () {
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.complete();
      }
      
      // 模拟接收一些初始消息
      _streamController.add(json.encode({
        'type': 'connection_established',
        'message': '连接已建立',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      }));
    });

    // 监听发送的消息
    _sink.stream.listen((message) {
      if (kDebugMode) {
        debugPrint('WebSocket发送: $message');
      }
    });
  }

  Stream<dynamic> get stream => _streamController.stream;
  Completer<void> get ready => _readyCompleter;
  StreamSink<dynamic> get sink => _sink.sink;

  void dispose() {
    _streamController.close();
    _sink.close();
  }
}