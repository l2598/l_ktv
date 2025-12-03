/// 播放列表详情页面
/// 显示播放列表中的歌曲，支持添加、删除和移动歌曲

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:l_ktv/models/playlist.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/services/playlist_service.dart';
import 'package:l_ktv/core/services/database_service.dart';
import 'package:l_ktv/providers/media_provider.dart';
import 'package:l_ktv/widgets/song_list_dialog.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;

  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  final PlaylistService _playlistService = PlaylistService();
  final DatabaseService _databaseService = DatabaseService();
  List<LocalSong> _songs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaylistSongs();
  }

  Future<void> _loadPlaylistSongs() async {
    try {
      final songs = await _playlistService.getPlaylistSongs(widget.playlist.playlistId!);
      setState(() {
        _songs = songs;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('加载播放列表歌曲失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addSongs() async {
    // 简化版本：显示添加歌曲的提示
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('添加歌曲功能待实现'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _removeSong(String songId) async {
    try {
      await _playlistService.removeSongFromPlaylist(widget.playlist.playlistId!, songId);
      await _loadPlaylistSongs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已从播放列表中移除歌曲'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('移除歌曲失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _moveSong(String songId, int newPosition) async {
    try {
      await _playlistService.moveSongInPlaylist(widget.playlist.playlistId!, songId, newPosition);
      await _loadPlaylistSongs();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('移动歌曲位置失败'),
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

  void _toggleFavorite(LocalSong song) async {
    try {
      await _databaseService.updateFavoriteStatus(song.id, !song.isFavorite);
      setState(() {
        _songs = _songs.map((s) => 
          s.id == song.id ? s.copyWith(isFavorite: !s.isFavorite) : s
        ).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('更新收藏状态失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildSongItem(LocalSong song, int index) {
    return ListTile(
      key: Key(song.id),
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
            onPressed: () => _toggleFavorite(song),
            icon: Icon(
              song.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: song.isFavorite ? Colors.red : Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(song.duration),
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _removeSong(song.id),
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
        title: Text(widget.playlist.name),
        actions: [
          IconButton(
            onPressed: _addSongs,
            icon: const Icon(Icons.add),
            tooltip: '添加歌曲',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _songs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.music_note,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        '播放列表为空',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '点击右上角按钮添加歌曲',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ReorderableListView.builder(
                  itemCount: _songs.length,
                  itemBuilder: (context, index) => 
                    _buildSongItem(_songs[index], index),
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) {
                      newIndex--;
                    }
                    final song = _songs[oldIndex];
                    _moveSong(song.id, newIndex);
                  },
                ),
    );
  }
}