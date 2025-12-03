/// 播放列表状态管理
/// 用于管理应用中的播放列表状态

import 'package:flutter/foundation.dart';
import 'package:l_ktv/models/playlist.dart';
import 'package:l_ktv/core/services/playlist_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final PlaylistService _playlistService = PlaylistService();
  List<Playlist> _playlists = [];
  Playlist? _currentPlaylist;
  bool _isLoading = false;

  List<Playlist> get playlists => _playlists;
  Playlist? get currentPlaylist => _currentPlaylist;
  bool get isLoading => _isLoading;

  /// 加载所有播放列表
  Future<void> loadPlaylists() async {
    _isLoading = true;
    notifyListeners();

    try {
      _playlists = await _playlistService.getAllPlaylists();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('加载播放列表失败: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 设置当前播放列表
  void setCurrentPlaylist(Playlist playlist) {
    _currentPlaylist = playlist;
    notifyListeners();
  }

  /// 创建新播放列表
  Future<int> createPlaylist(Playlist playlist) async {
    try {
      final playlistId = await _playlistService.createPlaylist(playlist);
      await loadPlaylists();
      return playlistId;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('创建播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 更新播放列表
  Future<void> updatePlaylist(Playlist playlist) async {
    try {
      await _playlistService.updatePlaylist(playlist);
      await loadPlaylists();
      
      // 如果更新的是当前播放列表，更新当前播放列表
      if (_currentPlaylist != null && _currentPlaylist!.playlistId == playlist.playlistId) {
        _currentPlaylist = playlist;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('更新播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 删除播放列表
  Future<void> deletePlaylist(int playlistId) async {
    try {
      await _playlistService.deletePlaylist(playlistId);
      await loadPlaylists();
      
      // 如果删除的是当前播放列表，清空当前播放列表
      if (_currentPlaylist != null && _currentPlaylist!.playlistId == playlistId) {
        _currentPlaylist = null;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('删除播放列表失败: $e');
      }
      rethrow;
    }
  }

  /// 获取收藏播放列表
  Future<Playlist?> getFavoritePlaylist() async {
    try {
      return await _playlistService.getFavoritePlaylist();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取收藏播放列表失败: $e');
      }
      return null;
    }
  }

  /// 获取最近播放播放列表
  Future<Playlist?> getRecentPlaylist() async {
    try {
      return await _playlistService.getRecentPlaylist();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取最近播放播放列表失败: $e');
      }
      return null;
    }
  }

  /// 添加歌曲到播放列表
  Future<void> addSongToPlaylist(int playlistId, String songId) async {
    try {
      await _playlistService.addSongToPlaylist(playlistId, songId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('添加歌曲到播放列表失败: $e');
      }
      rethrow;
    }
  }
}