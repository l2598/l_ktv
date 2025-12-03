import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/providers/artist_provider.dart';
import 'package:l_ktv/widgets/artist_list_item.dart';
import 'package:l_ktv/widgets/alphabet_index.dart';
import 'package:l_ktv/widgets/artist_search_bar.dart';
import 'package:l_ktv/screens/artist/artist_detail_screen.dart';

class ArtistScreen extends StatefulWidget {
  const ArtistScreen({Key? key}) : super(key: key);

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isSearching = false;
  final List<String> _indexLetters = generateArtistIndexLetters();

  @override
  void initState() {
    super.initState();
    // 初始化歌手数据
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.initialize();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleLetterTap(String letter) {
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.getArtistsByFirstLetter(letter);
    
    // 这里可以添加滚动到对应字母位置的逻辑
    // 由于没有具体的滚动位置信息，这里只是一个示例
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleArtistTap(String artistId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArtistDetailScreen(artistId: artistId),
      ),
    );
  }

  void _handleFavoriteTap(String artistId) {
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.toggleFavoriteArtist(artistId);
  }

  void _handleSearchFocus() {
    setState(() {
      _isSearching = true;
    });
  }

  void _handleClearSearch() {
    final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
    artistProvider.clearSearch();
    setState(() {
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('歌手'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Consumer<ArtistProvider>(
        builder: (context, artistProvider, child) {
          final artists = artistProvider.artists;
          final isLoading = artistProvider.isLoading;
          final searchQuery = artistProvider.searchQuery;
          final currentLetter = artistProvider.currentIndexLetter;

          return Column(
            children: [
              // 搜索栏
              ArtistSearchBar(
                query: searchQuery,
                onQueryChanged: artistProvider.searchArtists,
                onClear: _handleClearSearch,
                onFocusChanged: _handleSearchFocus,
              ),
              
              // 主要内容区域
              Expanded(
                child: Stack(
                  children: [
                    // 歌手列表
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.red,
                            ),
                          )
                        : artists.isEmpty
                            ? Center(
                                child: Text(
                                  searchQuery.isNotEmpty
                                      ? '未找到相关歌手'
                                      : '暂无歌手数据',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black45,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                itemCount: artists.length,
                                itemBuilder: (context, index) {
                                  final artist = artists[index];
                                  return ArtistListItem(
                                    artist: artist,
                                    onTap: () => _handleArtistTap(artist.id),
                                    onFavoriteTap: () => _handleFavoriteTap(artist.id),
                                    showFavoriteButton: true,
                                  );
                                },
                              ),
                    
                    // 字母索引（仅在非搜索状态下显示）
                    if (!searchQuery.isNotEmpty && !isLoading && artists.isNotEmpty)
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: AlphabetIndex(
                          letters: _indexLetters,
                          currentLetter: currentLetter,
                          onLetterTap: _handleLetterTap,
                          showHeader: true,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}