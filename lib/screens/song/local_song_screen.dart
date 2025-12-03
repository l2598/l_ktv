import 'package:flutter/material.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/models/local_song.dart';
import 'package:l_ktv/core/services/database_service.dart';
import 'package:l_ktv/core/services/sync_service.dart';
import 'package:l_ktv/components/common/alphabet_index.dart';
import 'package:intl/intl.dart';

class LocalSongScreen extends StatefulWidget {
  const LocalSongScreen({Key? key}) : super(key: key);

  @override
  State<LocalSongScreen> createState() => _LocalSongScreenState();
}

class _LocalSongScreenState extends State<LocalSongScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final SyncService _syncService = SyncService();
  
  List<LocalSong> _songs = [];
  List<LocalSong> _filteredSongs = [];
  String _searchQuery = '';
  String _selectedLetter = '';
  bool _isLoading = false;
  bool _isSyncing = false;
  int _syncProgress = 0;
  int _totalSongs = 0;
  Map<String, dynamic> _syncStatus = {
    'lastSyncTime': 0,
    'status': 'never',
    'totalSongs': 0,
    'syncedSongs': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadSongs();
    _loadSyncStatus();
  }

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 从数据库加载歌曲
      _songs = await _databaseService.getAllSongs();
      _filteredSongs = _songs;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载歌曲失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSyncStatus() async {
    try {
      _syncStatus = await _databaseService.getSyncStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载同步状态失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterSongs(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSongs = _songs;
      } else {
        _filteredSongs = _songs.where((song) =>
            song.title.toLowerCase().contains(query.toLowerCase()) ||
            song.artist.toLowerCase().contains(query.toLowerCase())).toList();
      }
    });
  }

  void _filterSongsByLetter(String letter) {
    setState(() {
      _selectedLetter = letter;
      if (letter.isEmpty) {
        _filteredSongs = _songs;
      } else {
        _filteredSongs = _songs.where((song) =>
            song.title.isNotEmpty &&
            song.title[0].toUpperCase() == letter).toList();
      }
    });
  }

  Future<void> _toggleFavorite(LocalSong song) async {
    try {
      await _databaseService.updateFavoriteStatus(
        song.id,
        !song.isFavorite,
      );
      // 重新加载歌曲列表
      await _loadSongs();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('更新收藏状态失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleTop(LocalSong song) async {
    try {
      await _databaseService.updateTopStatus(
        song.id,
        !song.isTop,
      );
      // 重新加载歌曲列表
      await _loadSongs();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('更新置顶状态失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSong(LocalSong song) async {
    try {
      await _databaseService.deleteSong(song.id);
      // 重新加载歌曲列表
      await _loadSongs();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('删除歌曲失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _startSync() async {
    setState(() {
      _isSyncing = true;
      _syncProgress = 0;
      _totalSongs = 0;
    });

    try {
      // 使用模拟同步过程
      final result = await _syncService.mockSyncProcess(
        onProgress: (synced, total) {
          setState(() {
            _syncProgress = synced;
            _totalSongs = total;
          });
        },
      );

      if (result['status'] == 'success') {
        // 同步成功，重新加载歌曲列表
        await _loadSongs();
        await _loadSyncStatus();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('同步成功: ${result['syncedSongs']} 首歌曲'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // 同步失败
        if (mounted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('同步失败: ${result['message']}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('同步失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSyncing = false;
      });
    }
  }

  String _formatSyncTime(int timestamp) {
    if (timestamp == 0) {
      return '从未同步';
    }
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkColor,
      appBar: AppBar(
        title: const Text('本地曲库'),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '搜索歌曲、歌手',
                hintStyle: const TextStyle(color: Color(0xFF666666)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF666666)),
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
              onChanged: _filterSongs,
            ),
          ),

          // 同步状态和控制
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '曲库同步',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    MetalButton(
                      onPressed: () => _startSync(),
                      disabled: _isSyncing,
                      child: _isSyncing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              '同步',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '上次同步: ${_formatSyncTime(_syncStatus['lastSyncTime'])}',
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 12,
                  ),
                ),
                Text(
                  '本地歌曲: ${_syncStatus['totalSongs']} 首',
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 12,
                  ),
                ),
                if (_isSyncing) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _totalSongs > 0 ? _syncProgress / _totalSongs : 0,
                    backgroundColor: const Color(0xFF333333),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE57373)),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '正在同步: $_syncProgress / $_totalSongs',
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 字母索引
          AlphabetIndex(
            letters: List.generate(26, (index) => String.fromCharCode(65 + index)),
            onLetterTap: _filterSongsByLetter,
            selectedLetter: _selectedLetter,
          ),

          // 歌曲列表
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE57373),
                    ),
                  )
                : _filteredSongs.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isNotEmpty
                              ? '没有找到匹配的歌曲'
                              : '本地曲库为空，请点击"同步"按钮从远程同步歌曲',
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredSongs.length,
                        itemBuilder: (context, index) {
                          final song = _filteredSongs[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                // 歌曲信息
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (song.isTop)
                                            const Padding(
                                              padding: EdgeInsets.only(right: 8),
                                              child: Icon(
                                                Icons.push_pin,
                                                color: Color(0xFFE57373),
                                                size: 16,
                                              ),
                                            ),
                                          Text(
                                            song.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        song.artist,
                                        style: const TextStyle(
                                          color: Color(0xFF999999),
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (song.playCount > 0)
                                        Text(
                                          '播放次数: ${song.playCount}',
                                          style: const TextStyle(
                                            color: Color(0xFF666666),
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                // 操作按钮
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        song.isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: song.isFavorite
                                            ? Colors.red
                                            : const Color(0xFF999999),
                                        size: 20,
                                      ),
                                      onPressed: () => _toggleFavorite(song),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        song.isTop
                                            ? Icons.push_pin
                                            : Icons.push_pin_outlined,
                                        color: song.isTop
                                            ? Colors.white
                                            : const Color(0xFF999999),
                                        size: 20,
                                      ),
                                      onPressed: () => _toggleTop(song),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Color(0xFF999999),
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            backgroundColor: AppTheme.darkColor,
                                            title: const Text(
                                              '删除歌曲',
                                              style: TextStyle(color: Colors.white),
                                            ),
                                            content: Text(
                                              '确定要删除 "${song.title}" 吗？',
                                              style: const TextStyle(
                                                  color: Color(0xFFCCCCCC)),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text('取消'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  _deleteSong(song);
                                                },
                                                child: const Text('删除'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}