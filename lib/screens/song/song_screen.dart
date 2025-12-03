/// 点歌页面
/// 提供歌曲搜索、分类浏览和点歌功能

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/providers/playlist_provider.dart';
import 'package:l_ktv/providers/cast_provider.dart';
import 'package:l_ktv/providers/media_provider.dart';

class SongScreen extends StatefulWidget {
  const SongScreen({Key? key}) : super(key: key);

  @override
  State<SongScreen> createState() => _SongScreenState();
}

class _SongScreenState extends State<SongScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Song> _songs = [];
  List<Song> _filteredSongs = [];
  bool _isLoading = false;
  String _currentCategory = '热门';

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
    });

    // 模拟加载歌曲数据
    await Future.delayed(const Duration(seconds: 1));
    
    _songs = [
      Song(
        id: '1',
        title: 'Fly Me To The Moon',
        artist: 'Frank Sinatra',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: '',
        videoUrl: 'https://example.com/video/sample1.mp4',
        duration: const Duration(minutes: 3, seconds: 45),
      ),
      Song(
        id: '2',
        title: 'My Way',
        artist: 'Frank Sinatra',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: '',
        videoUrl: 'https://example.com/video/sample2.mp4',
        duration: const Duration(minutes: 4, seconds: 30),
      ),
      Song(
        id: '3',
        title: 'New York, New York',
        artist: 'Frank Sinatra',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: '',
        videoUrl: 'https://example.com/video/sample3.mp4',
        duration: const Duration(minutes: 3, seconds: 50),
      ),
      Song(
        id: '4',
        title: 'The Way You Look Tonight',
        artist: 'Frank Sinatra',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: '',
        videoUrl: 'https://example.com/video/sample4.mp4',
        duration: const Duration(minutes: 3, seconds: 28),
      ),
      Song(
        id: '5',
        title: 'Come Fly With Me',
        artist: 'Frank Sinatra',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: '',
        videoUrl: 'https://example.com/video/sample5.mp4',
        duration: const Duration(minutes: 3, seconds: 15),
      ),
    ];

    _filteredSongs = _songs;
    setState(() {
      _isLoading = false;
    });
  }

  void _onSearchTextChanged(String text) {
    setState(() {
      _filteredSongs = _songs.where((song) =>
        song.title.toLowerCase().contains(text.toLowerCase()) ||
        song.artist.toLowerCase().contains(text.toLowerCase())
      ).toList();
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _currentCategory = category;
      // 这里可以根据分类筛选歌曲
      _filteredSongs = _songs;
    });
  }

  void _addToPlaylist(Song song) async {
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    try {
      // 这里简化处理，添加到默认播放列表
      // 实际应用中应该让用户选择播放列表
      await playlistProvider.addSongToPlaylist(1, song.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已添加 ${song.title} 到播放列表')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加失败: $e')),
        );
      }
    }
  }

  void _playNow(Song song) async {
    try {
      // 检查videoUrl是否为空
      if (song.videoUrl == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('视频链接不可用'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      
      // 使用media_provider播放视频
      final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
      await mediaProvider.playVideo(song.videoUrl!);
      
      // 如果正在投屏，更新投屏内容
      if (mounted) {
        final castProvider = Provider.of<CastProvider>(context, listen: false);
        if (castProvider.isCasting) {
          castProvider.updateCastingSong(song);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('播放失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.darkColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 搜索栏
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchTextChanged,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: '搜索歌曲、歌手',
                hintStyle: const TextStyle(color: Color(0xFF999999)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF999999)),
                filled: true,
                fillColor: const Color(0xFF333333),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // 分类标签
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryButton('热门'),
                _buildCategoryButton('新歌'),
                _buildCategoryButton('流行'),
                _buildCategoryButton('经典'),
                _buildCategoryButton('摇滚'),
                _buildCategoryButton('民谣'),
                _buildCategoryButton('爵士'),
                _buildCategoryButton('电子'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 歌曲列表
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredSongs.isEmpty
                    ? const Center(child: Text('没有找到歌曲', style: TextStyle(color: Color(0xFF999999))))
                    : ListView.builder(
                        itemCount: _filteredSongs.length,
                        itemBuilder: (context, index) {
                          final song = _filteredSongs[index];
                          return _buildSongItem(song);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String category) {
    final isSelected = _currentCategory == category;
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: TextButton(
        onPressed: () => _onCategoryChanged(category),
        style: TextButton.styleFrom(
          backgroundColor: isSelected ? const Color(0xFFE57373) : const Color(0xFF333333),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF999999),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSongItem(Song song) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // 歌曲封面
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(song.albumCover),
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(width: 16),

          // 歌曲信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  song.artist,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${song.duration.inMinutes}:${(song.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // 操作按钮
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.play_circle_outline, color: Color(0xFFE57373)),
                onPressed: () => _playNow(song),
                tooltip: '立即播放',
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF999999)),
                onPressed: () => _addToPlaylist(song),
                tooltip: '添加到列表',
              ),
            ],
          ),
        ],
      ),
    );
  }
}