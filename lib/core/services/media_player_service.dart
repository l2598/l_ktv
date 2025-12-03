/// 媒体播放器服务
/// 使用media_kit实现跨平台视频播放和音轨切换功能

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:flutter/foundation.dart';

class MediaPlayerService {
  static final MediaPlayerService _instance = MediaPlayerService._privateConstructor();
  factory MediaPlayerService() => _instance;
  MediaPlayerService._privateConstructor();

  Player? _player;
  VideoController? _videoController;
  bool _isInitialized = false;

  // 获取播放器实例
  Player? get player => _player;
  
  // 获取视频控制器实例
  VideoController? get videoController => _videoController;

  // 初始化媒体播放器
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 初始化media_kit
      MediaKit.ensureInitialized();
      
      // 创建播放器实例
      _player = Player();
      _videoController = VideoController(_player!);
      
      _isInitialized = true;
      if (kDebugMode) {
        debugPrint('媒体播放器初始化成功');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('媒体播放器初始化失败: $e');
      }
      rethrow;
    }
  }

  // 播放视频
  Future<void> playVideo(String videoUrl) async {
    if (!_isInitialized || _player == null) {
      await initialize();
    }

    try {
      await _player!.open(
        Media(videoUrl),
        play: true,
      );
      if (kDebugMode) {
        debugPrint('开始播放视频: $videoUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('播放视频失败: $e');
      }
      rethrow;
    }
  }

  // 暂停播放
  Future<void> pause() async {
    if (_player != null) {
      await _player!.pause();
    }
  }

  // 恢复播放
  Future<void> play() async {
    if (_player != null) {
      await _player!.play();
    }
  }

  // 切换播放/暂停状态
  Future<void> togglePlayPause() async {
    if (_player != null) {
      if (_player!.state.playing) {
        await pause();
      } else {
        await play();
      }
    }
  }

  // 跳转到指定位置
  Future<void> seek(Duration position) async {
    if (_player != null) {
      await _player!.seek(position);
    }
  }

  // 设置音量
  Future<void> setVolume(double volume) async {
    if (_player != null) {
      await _player!.setVolume(volume);
    }
  }

  // 获取当前播放状态
  Future<bool> isPlaying() async {
    if (_player != null) {
      return _player!.state.playing;
    }
    return false;
  }

  // 获取当前播放位置
  Future<Duration> getPosition() async {
    if (_player != null) {
      return _player!.state.position;
    }
    return Duration.zero;
  }

  // 获取视频总时长
  Future<Duration> getDuration() async {
    if (_player != null) {
      return _player!.state.duration;
    }
    return Duration.zero;
  }

  // 获取可用的音轨列表
  Future<List<AudioTrack>> getAudioTracks() async {
    if (_player != null) {
      return _player!.state.tracks.audio;
    }
    return [];
  }

  // 切换音轨
  Future<void> setAudioTrack(int index) async {
    if (_player != null) {
      final tracks = await getAudioTracks();
      if (index >= 0 && index < tracks.length) {
        await _player!.setAudioTrack(tracks[index]);
        if (kDebugMode) {
        debugPrint('切换到音轨: ${tracks[index].title}');
      }
      }
    }
  }

  // 获取当前音轨索引
  Future<int> getCurrentAudioTrackIndex() async {
    if (_player != null) {
      final tracks = await getAudioTracks();
      final current = _player!.state.track.audio;
      for (int i = 0; i < tracks.length; i++) {
        if (tracks[i].id == current.id) {
          return i;
        }
      }
        }
    return -1;
  }

  // 获取视频控制器（用于UI渲染）
  VideoController? getVideoController() {
    return _videoController;
  }

  // 释放资源
  Future<void> dispose() async {
    if (_player != null) {
      await _player?.dispose();
      _player = null;
    }
    
    _videoController = null;
    _isInitialized = false;
    if (kDebugMode) {
      debugPrint('媒体播放器资源已释放');
    }
  }

  // 检查是否支持平台
  static bool isPlatformSupported() {
    return kIsWeb || 
           defaultTargetPlatform == TargetPlatform.android ||
           defaultTargetPlatform == TargetPlatform.iOS ||
           defaultTargetPlatform == TargetPlatform.windows ||
           defaultTargetPlatform == TargetPlatform.macOS ||
           defaultTargetPlatform == TargetPlatform.linux;
  }
}