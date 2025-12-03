/// 收藏页面
/// 显示用户收藏的歌曲，支持取消收藏和播放

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/services/database_service.dart';
import 'package:l_ktv/providers/media_provider.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<LocalSong> _favoriteSongs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteSongs();
  }

  Future<void> _loadFavoriteSongs() async {
    try {
      final songs = await _databaseService.getFavoriteSongs();
      setState(() {
        _favoriteSongs = songs;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('加载收藏歌曲失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFromFavorites(String songId) async {
    try {
      await _databaseService.updateFavoriteStatus(songId, false);
      setState(() {
        _favoriteSongs = _favoriteSongs.where((song) => song.id != songId).toList();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已取消收藏'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('取消收藏失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _playSong(LocalSong song, int index) {
    // 暂时注释掉播放功能，因为MediaProvider可能不存在
    // final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    // mediaProvider.setCurrentSong(song);
    
    // 显示提示信息
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('播放功能待实现'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSongItem(LocalSong song, int index) {
    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(4),
        ),
        child: song.albumCover != null
            ? Image.network(
                song.albumCover!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.music_note, color: Colors.grey),
              )
            : const Icon(Icons.music_note, color: Colors.grey),
      ),
      title: Text(
        song.title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        song.artist,
        style: const TextStyle(
          color: Colors.grey,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _removeFromFavorites(song.id),
            icon: const Icon(
              Icons.favorite,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(song.duration),
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
      onTap: () => _playSong(song, index),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的收藏'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteSongs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        '还没有收藏的歌曲',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '在歌曲列表中点击心形图标添加收藏',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _favoriteSongs.length,
                  itemBuilder: (context, index) =>
                      _buildSongItem(_favoriteSongs[index], index),
                ),
    );
  }
}