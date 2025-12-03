import 'package:flutter/foundation.dart';
import 'package:l_ktv/models/artist.dart';
import 'package:l_ktv/core/services/artist_service.dart';
import 'package:l_ktv/core/services/database_service.dart';

class ArtistProvider extends ChangeNotifier {
  final ArtistService _artistService;
  final DatabaseService _databaseService;

  List<Artist> _artists = [];
  List<Artist> _favoriteArtists = [];
  List<Artist> _filteredArtists = [];
  Artist? _selectedArtist;
  bool _isLoading = false;
  String _searchQuery = '';
  String _currentIndexLetter = '';
  String _detailIndexLetter = ''; // 用于歌手详情页面的字母索引

  ArtistProvider(this._artistService, this._databaseService);

  List<Artist> get artists => _filteredArtists.isNotEmpty ? _filteredArtists : _artists;
  List<Artist> get favoriteArtists => _favoriteArtists;
  Artist? get selectedArtist => _selectedArtist;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get currentIndexLetter => _currentIndexLetter;
  String get detailIndexLetter => _detailIndexLetter;

  // 初始化歌手数据
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 从数据库加载歌手数据
      final dbArtists = await _artistService.getAllArtists();
      _artists = dbArtists;
      
      // 加载收藏的歌手
      final favArtists = await _databaseService.getFavoriteArtists();
      _favoriteArtists = favArtists;
      
      // 更新歌手的收藏状态
      _updateArtistsFavoriteStatus();
      
      // 按名称排序
      _sortArtists();
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize artists: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 搜索歌手
  Future<void> searchArtists(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _filteredArtists = [];
    } else {
      final lowercaseQuery = query.toLowerCase();
      _filteredArtists = _artists.where((artist) {
        // 按名称搜索
        if (artist.name.toLowerCase().contains(lowercaseQuery)) return true;
        
        // 按拼音搜索
        if (artist.pinyin?.toLowerCase().contains(lowercaseQuery) ?? false) return true;
        
        // 按首字母搜索
        if (artist.firstLetter?.toLowerCase() == lowercaseQuery) return true;
        
        return false;
      }).toList();
      
      // 对搜索结果排序
      _filteredArtists.sort((a, b) => a.name.compareTo(b.name));
    }
    
    notifyListeners();
  }

  // 根据首字母获取歌手
  List<Artist> getArtistsByFirstLetter(String letter) {
    _currentIndexLetter = letter;
    
    final targetArtists = _searchQuery.isEmpty ? _artists : _filteredArtists;
    
    if (letter.isEmpty || letter == '#') {
      // 返回非字母开头的歌手（数字、符号等）
      return targetArtists.where((artist) {
        final firstChar = artist.firstLetter?.isNotEmpty == true ? artist.firstLetter![0] : '';
        return !RegExp(r'[A-Za-z]').hasMatch(firstChar);
      }).toList();
    } else {
      // 返回指定字母开头的歌手
      return targetArtists.where((artist) {
        return artist.firstLetter?.toUpperCase() == letter.toUpperCase();
      }).toList();
    }
  }

  // 设置歌手详情页面的当前索引字母
  void setDetailIndexLetter(String letter) {
    _detailIndexLetter = letter;
    notifyListeners();
  }

  // 获取歌手详情
  Future<void> getArtistDetail(String artistId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 先从本地数据库获取
      final dbArtist = await _databaseService.getArtistById(artistId);
      
      if (dbArtist != null) {
        _selectedArtist = dbArtist;
      } else {
        // 如果本地没有，尝试从网络获取
        final artist = await _artistService.getArtistDetail(artistId);
        if (artist != null) {
          _selectedArtist = artist;
          // 保存到数据库
          await _databaseService.insertArtist(artist);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get artist detail: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 收藏/取消收藏歌手
  Future<void> toggleFavoriteArtist(String artistId) async {
    try {
      final artist = _artists.firstWhere((a) => a.id == artistId);
      final isFavorite = !artist.isFavorite;
      
      // 更新内存中的状态
      final updatedArtist = artist.copyWith(isFavorite: isFavorite);
      final index = _artists.indexOf(artist);
      if (index != -1) {
        _artists[index] = updatedArtist;
      }
      
      // 更新收藏列表
      if (isFavorite) {
        if (!_favoriteArtists.contains(updatedArtist)) {
          _favoriteArtists.add(updatedArtist);
        }
      } else {
        _favoriteArtists.removeWhere((a) => a.id == artistId);
      }
      
      // 更新数据库
      await _databaseService.updateArtistFavoriteStatus(artistId, isFavorite);
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Failed to toggle favorite artist: $e');
      }
    }
  }

  // 从网络获取歌手列表
  Future<void> fetchArtistsFromNetwork({
    required String platform,
    required int limit,
    required int offset,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final artists = await _artistService.getArtistList(
        platform: platform,
        limit: limit,
        offset: offset,
      );
      
      // 保存到数据库
      for (var artist in artists) {
        await _databaseService.insertArtist(artist);
      }
      
      // 重新加载数据
      await initialize();
    } catch (e) {
      if (kDebugMode) {
        print('Failed to fetch artists from network: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 清空搜索
  void clearSearch() {
    _searchQuery = '';
    _filteredArtists = [];
    notifyListeners();
  }

  // 辅助方法：更新歌手的收藏状态
  void _updateArtistsFavoriteStatus() {
    final favoriteIds = _favoriteArtists.map((a) => a.id).toSet();
    
    for (int i = 0; i < _artists.length; i++) {
      if (favoriteIds.contains(_artists[i].id)) {
        _artists[i] = _artists[i].copyWith(isFavorite: true);
      }
    }
  }

  // 辅助方法：对歌手列表排序
  void _sortArtists() {
    _artists.sort((a, b) {
      // 首先按首字母排序
      if (a.firstLetter != null && b.firstLetter != null) {
        final compare = a.firstLetter!.compareTo(b.firstLetter!);
        if (compare != 0) return compare;
      }
      
      // 首字母相同则按名称排序
      return a.name.compareTo(b.name);
    });
  }
}