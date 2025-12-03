/// 媒体播放状态管理
/// 用于管理应用中的视频播放状态和音轨切换

import 'package:flutter/material.dart';
import 'package:l_ktv/core/services/media_player_service.dart';

class MediaProvider extends ChangeNotifier {
  final MediaPlayerService _playerService = MediaPlayerService();
  bool _isPlaying = false;
  bool _isLoading = false;
  String? _currentVideoUrl;
  List<dynamic> _audioTracks = [];
  int _currentAudioTrackIndex = -1;

  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  String? get currentVideoUrl => _currentVideoUrl;
  List<dynamic> get audioTracks => _audioTracks;
  int get currentAudioTrackIndex => _currentAudioTrackIndex;

  /// 初始化播放器
  Future<void> initializePlayer() async {
    try {
      await _playerService.initialize();
      notifyListeners();
    } catch (e) {
      print('初始化播放器失败: $e');
    }
  }

  /// 播放视频
  Future<void> playVideo(String videoUrl) async {
    if (_currentVideoUrl == videoUrl && _isPlaying) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _playerService.playVideo(videoUrl);
      _currentVideoUrl = videoUrl;
      _isPlaying = true;
      
      // 获取音轨信息
      _audioTracks = await _playerService.getAudioTracks();
      _currentAudioTrackIndex = await _playerService.getCurrentAudioTrackIndex();
    } catch (e) {
      print('播放视频失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 暂停播放
  Future<void> pause() async {
    try {
      await _playerService.pause();
      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      print('暂停播放失败: $e');
    }
  }

  /// 恢复播放
  Future<void> play() async {
    try {
      await _playerService.play();
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      print('恢复播放失败: $e');
    }
  }

  /// 切换播放/暂停状态
  Future<void> togglePlayPause() async {
    try {
      await _playerService.togglePlayPause();
      _isPlaying = !_isPlaying;
      notifyListeners();
    } catch (e) {
      print('切换播放状态失败: $e');
    }
  }

  /// 跳转到指定位置
  Future<void> seek(Duration position) async {
    try {
      await _playerService.seek(position);
      notifyListeners();
    } catch (e) {
      print('跳转失败: $e');
    }
  }

  /// 设置音量
  Future<void> setVolume(double volume) async {
    try {
      await _playerService.setVolume(volume);
      notifyListeners();
    } catch (e) {
      print('设置音量失败: $e');
    }
  }

  /// 切换音轨
  Future<void> switchAudioTrack(int index) async {
    if (index < 0 || index >= _audioTracks.length) return;

    try {
      await _playerService.setAudioTrack(index);
      _currentAudioTrackIndex = index;
      notifyListeners();
    } catch (e) {
      print('切换音轨失败: $e');
    }
  }

  /// 刷新音轨信息
  Future<void> refreshAudioTracks() async {
    try {
      _audioTracks = await _playerService.getAudioTracks();
      _currentAudioTrackIndex = await _playerService.getCurrentAudioTrackIndex();
      notifyListeners();
    } catch (e) {
      print('刷新音轨信息失败: $e');
    }
  }

  /// 获取当前播放位置
  Future<Duration> getCurrentPosition() async {
    try {
      return await _playerService.getPosition();
    } catch (e) {
      print('获取播放位置失败: $e');
      return Duration.zero;
    }
  }

  /// 获取视频总时长
  Future<Duration> getDuration() async {
    try {
      return await _playerService.getDuration();
    } catch (e) {
      print('获取视频时长失败: $e');
      return Duration.zero;
    }
  }

  /// 释放资源
  @override
  Future<void> dispose() async {
    try {
      await _playerService.dispose();
    } catch (e) {
      print('释放播放器资源失败: $e');
    }
  }
}