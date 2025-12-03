/// 播放列表页面
/// 显示所有播放列表，支持创建、编辑和删除播放列表

import 'package:flutter/material.dart';

import 'package:l_ktv/models/playlist.dart';
import 'package:l_ktv/core/services/playlist_service.dart';
import 'package:l_ktv/screens/playlist/playlist_detail_screen.dart';
import 'package:l_ktv/screens/playlist/create_playlist_dialog.dart';
import 'package:l_ktv/screens/playlist/edit_playlist_dialog.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final PlaylistService _playlistService = PlaylistService();
  List<Playlist> _playlists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaylists();
  }

  Future<void> _loadPlaylists() async {
    try {
      final playlists = await _playlistService.getAllPlaylists();
      setState(() {
        _playlists = playlists;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('加载播放列表失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createPlaylist() async {
    final result = await showDialog(
      context: context,
      builder: (context) => const CreatePlaylistDialog(),
    );

    if (result == true) {
      await _loadPlaylists();
    }
  }

  Future<void> _editPlaylist(Playlist playlist) async {
    final result = await showDialog(
      context: context,
      builder: (context) => EditPlaylistDialog(playlist: playlist),
    );

    if (result == true) {
      await _loadPlaylists();
    }
  }

  Future<void> _deletePlaylist(int playlistId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除播放列表'),
        content: const Text('确定要删除这个播放列表吗？此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _playlistService.deletePlaylist(playlistId);
        await _loadPlaylists();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('删除播放列表失败'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _openPlaylistDetail(Playlist playlist) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaylistDetailScreen(playlist: playlist),
      ),
    ).then((_) {
      // 返回时刷新播放列表
      _loadPlaylists();
    });
  }

  Widget _buildPlaylistCard(Playlist playlist) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => _openPlaylistDetail(playlist),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 播放列表封面
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: playlist.isSystem ? Colors.grey[800] : Colors.grey[700],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: playlist.coverImage != null
                    ? Image.network(
                        playlist.coverImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaylistIcon(playlist),
                      )
                    : _buildPlaylistIcon(playlist),
              ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        playlist.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (playlist.description != null &&
                          playlist.description!.isNotEmpty)
                        Text(
                          playlist.description!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        '${playlist.songCount} 首歌曲',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () => _editPlaylist(playlist),
                    ),
                    if (!playlist.isSystem)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deletePlaylist(playlist.playlistId!),
                      ),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
  }

  Widget _buildPlaylistIcon(Playlist playlist) {
    IconData icon;
    if (playlist.name.contains('喜欢') || playlist.name.contains('收藏')) {
      icon = Icons.favorite;
    } else if (playlist.name.contains('最近') || playlist.name.contains('历史')) {
      icon = Icons.history;
    } else if (playlist.name.contains('本地')) {
      icon = Icons.storage;
    } else {
      icon = Icons.music_note;
    }

    return Center(
      child: Icon(
        icon,
        size: 32,
        color: playlist.isSystem ? Colors.white : Colors.grey[400],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('播放列表'),
        actions: [
          IconButton(
            onPressed: _createPlaylist,
            icon: const Icon(Icons.add),
            tooltip: '创建播放列表',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _playlists.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.playlist_play,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        '还没有播放列表',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '点击右上角按钮创建播放列表',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _playlists.length,
                  itemBuilder: (context, index) =>
                      _buildPlaylistCard(_playlists[index]),
                ),
    );
  }
}