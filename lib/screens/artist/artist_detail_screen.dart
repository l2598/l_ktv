import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/providers/artist_provider.dart';
import 'package:l_ktv/core/services/artist_service.dart';

class ArtistDetailScreen extends StatefulWidget {
  final String artistId;

  const ArtistDetailScreen({Key? key, required this.artistId}) : super(key: key);

  @override
  State<ArtistDetailScreen> createState() => _ArtistDetailScreenState();
}

class _ArtistDetailScreenState extends State<ArtistDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<String> _tabs = ['详情', '歌曲', '专辑'];
  int _currentTabIndex = 0;
  List<Map<String, dynamic>> _songs = [];
  List<Map<String, dynamic>> _albums = [];
  bool _isLoadingSongs = false;
  bool _isLoadingAlbums = false;

  @override
  void initState() {
    super.initState();
    // 获取歌手详情
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.getArtistDetail(widget.artistId);
    
    // 加载热门歌曲
    _loadHotSongs();
  }

  Future<void> _loadHotSongs() async {
    setState(() {
      _isLoadingSongs = true;
    });

    try {
      // 模拟获取热门歌曲数据
      final songs = List.generate(10, (index) => {
        'id': '${widget.artistId}_song_$index',
        'title': '热门歌曲 ${index + 1}',
        'artist': '艺术家名称',
        'duration': '3:${(index * 5).toString().padLeft(2, '0')}',
        'albumCover': 'https://picsum.photos/200/200?random=$index',
      });
      setState(() {
        _songs = songs;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('加载歌曲失败'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingSongs = false;
      });
    }
  }

  Future<void> _loadAlbums() async {
    setState(() {
      _isLoadingAlbums = true;
    });

    try {
      // 模拟获取专辑数据
      final albums = List.generate(8, (index) => {
        'id': '${widget.artistId}_album_$index',
        'name': '专辑名称 ${index + 1}',
        'cover': 'https://picsum.photos/300/300?random=$index',
        'releaseDate': '202${index % 4}-${(index % 12) + 1}-${(index % 28) + 1}',
        'songCount': 10 + (index % 5),
      });
      setState(() {
        _albums = albums;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('加载专辑失败'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingAlbums = false;
      });
    }
  }

  void _handleTabChange(int index) {
    setState(() {
      _currentTabIndex = index;
    });

    // 如果切换到专辑标签，加载专辑数据
    if (index == 2 && _albums.isEmpty) {
      _loadAlbums();
    }
  }

  void _handleFavoriteTap() {
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.toggleFavoriteArtist(widget.artistId);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<ArtistProvider>(
        builder: (context, artistProvider, child) {
          final artist = artistProvider.selectedArtist;
          final isLoading = artistProvider.isLoading;

          if (isLoading || artist == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.red,
              ),
            );
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              // 头部信息
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                elevation: 0,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.black,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      artist.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: artist.isFavorite ? Colors.red : Colors.black,
                    ),
                    onPressed: _handleFavoriteTap,
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 背景图
                      artist.avatar != null && artist.avatar!.isNotEmpty
                          ? Image.network(
                              artist.avatar!,
                              fit: BoxFit.cover,
                              color: Colors.black54,
                              colorBlendMode: BlendMode.darken,
                            )
                          : Container(
                              color: Colors.black54,
                            ),
                      // 渐变遮罩
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.87),
                            ],
                          ),
                        ),
                      ),
                      // 歌手信息
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        // padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artist.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (artist.nationality != null)
                                  Text(
                                    artist.nationality!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white70,
                                    ),
                                  ),
                                if (artist.nationality != null && artist.gender != null)
                                  const SizedBox(width: 12),
                                if (artist.gender != null)
                                  Text(
                                    artist.gender!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white70,
                                    ),
                                  ),
                                if (artist.debutYear != null)
                                  const SizedBox(width: 12),
                                if (artist.debutYear != null)
                                  Text(
                                    '${artist.debutYear}年出道',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white70,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 标签栏
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  tabs: _tabs,
                  currentIndex: _currentTabIndex,
                  onTabChange: _handleTabChange,
                ),
              ),

              // 内容区域
              SliverFillRemaining(
                child: _buildTabContent(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_currentTabIndex) {
      case 0:
        return _buildDetailTab();
      case 1:
        return _buildSongsTab();
      case 2:
        return _buildAlbumsTab();
      default:
        return Container();
    }
  }

  Widget _buildDetailTab() {
    final artist = Provider.of<ArtistProvider>(context).selectedArtist!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 简介
          if (artist.bio != null && artist.bio!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '简介',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  artist.bio!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),

          // 基本信息
          const Text(
            '基本信息',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          
          _buildInfoRow('生日', artist.birthday),
          _buildInfoRow('星座', artist.constellation),
          _buildInfoRow('国籍', artist.nationality),
          _buildInfoRow('身高', artist.height),
          _buildInfoRow('体重', artist.weight),
          _buildInfoRow('血型', artist.bloodType),
          _buildInfoRow('出生地', artist.birthplace),
          _buildInfoRow('经纪公司', artist.agency),
          _buildInfoRow('出道年份', artist.debutYear),
          _buildInfoRow('音乐平台', _getPlatformName(artist.musicPlatform)),
        ],
      ),
    );
  }

  Widget _buildSongsTab() {
    if (_isLoadingSongs) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.red,
        ),
      );
    }

    if (_songs.isEmpty) {
      return const Center(
        child: Text(
          '暂无歌曲数据',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black45,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _songs.length,
      itemBuilder: (context, index) {
        final song = _songs[index];
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.black12,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // 歌曲序号
              SizedBox(
                width: 30,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black45,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // 歌曲信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song['title'] ?? '未知歌曲',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      song['album'] ?? '未知专辑',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              // 播放按钮
              IconButton(
                icon: const Icon(
                  Icons.play_circle_outline,
                  size: 24,
                  color: Colors.black45,
                ),
                onPressed: () {
                  // 播放歌曲的逻辑
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('播放歌曲: ${song['title']}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlbumsTab() {
    if (_isLoadingAlbums) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.red,
        ),
      );
    }

    if (_albums.isEmpty) {
      return const Center(
        child: Text(
          '暂无专辑数据',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black45,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        childAspectRatio: 0.75,
      ),
      itemCount: _albums.length,
      itemBuilder: (context, index) {
        final album = _albums[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 专辑封面
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: album['cover'] != null && album['cover'].toString().isNotEmpty
                  ? Image.network(
                      album['cover'].toString(),
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: 150,
                        color: Colors.black12,
                        child: const Icon(
                          Icons.album,
                          size: 40,
                          color: Colors.black26,
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 150,
                      color: Colors.black12,
                      child: const Icon(
                        Icons.album,
                        size: 40,
                        color: Colors.black26,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            
            // 专辑名称
            Text(
              album['title'] ?? '未知专辑',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            
            // 发行日期
            Text(
              album['releaseDate'] ?? '未知日期',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black45,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    if (value == null || value.isEmpty) {
      return Container();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black45,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _getPlatformName(String? platform) {
    switch (platform?.toLowerCase()) {
      case 'qq':
        return 'QQ音乐';
      case 'netease':
        return '网易云音乐';
      case 'kugou':
        return '酷狗音乐';
      default:
        return '未知平台';
    }
  }
}

// 标签栏代理类
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final List<String> tabs;
  final int currentIndex;
  final ValueChanged<int> onTabChange;

  _TabBarDelegate({
    required this.tabs,
    required this.currentIndex,
    required this.onTabChange,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isActive = index == currentIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChange(index),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tabs[index],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        color: isActive ? Colors.red : Colors.black54,
                      ),
                    ),
                    if (isActive)
                      Container(
                        width: 20,
                        height: 2,
                        color: Colors.red,
                        margin: const EdgeInsets.only(top: 4),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  double get maxExtent => 50;

  @override
  double get minExtent => 50;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}