import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:l_ktv/models/artist.dart';
import 'package:l_ktv/core/services/scraper_service.dart';

class ArtistService {
  final ScraperService _scraperService;
  final http.Client _client;

  ArtistService({
    required ScraperService scraperService,
    http.Client? client,
  })  : _scraperService = scraperService,
        _client = client ?? http.Client();

  // 获取歌手列表
  Future<List<Artist>> getArtistList({
    required String platform,
    required int limit,
    required int offset,
  }) async {
    try {
      switch (platform.toLowerCase()) {
        case 'qq':
          return await _scraperService.getQQMusicArtists(limit: limit, offset: offset);
        case 'netease':
          return await _scraperService.getNeteaseMusicArtists(limit: limit, offset: offset);
        case 'kugou':
          return await _scraperService.getKugouMusicArtists(limit: limit, offset: offset);
        default:
          throw Exception('Unsupported platform: $platform');
      }
    } catch (e) {
      log('Failed to get artist list: $e');
      return [];
    }
  }
  
  // 获取所有歌手
  Future<List<Artist>> getAllArtists() async {
    return [];
  }

  // 获取歌手详情
  Future<Artist?> getArtistDetail(String artistId) async {
    try {
      // 从歌手ID解析平台信息
      final parts = artistId.split('_');
      if (parts.length != 2) {
        throw Exception('Invalid artistId format');
      }

      final platform = parts[0];
      final realId = parts[1];

      switch (platform.toLowerCase()) {
        case 'qq':
          return await _scraperService.getQQMusicArtistDetail(realId);
        case 'netease':
          return await _scraperService.getNeteaseMusicArtistDetail(realId);
        case 'kugou':
          return await _scraperService.getKugouMusicArtistDetail(realId);
        default:
          throw Exception('Unsupported platform: $platform');
      }
    } catch (e) {
      log('Failed to get artist detail: $e');
      return null;
    }
  }

  // 搜索歌手
  Future<List<Artist>> searchArtists({
    required String keyword,
    String platform = 'qq',
    int limit = 20,
  }) async {
    try {
      switch (platform.toLowerCase()) {
        case 'qq':
          return await _scraperService.searchQQMusicArtists(keyword, limit: limit);
        case 'netease':
          return await _scraperService.searchNeteaseMusicArtists(keyword, limit: limit);
        case 'kugou':
          return await _scraperService.searchKugouMusicArtists(keyword, limit: limit);
        default:
          throw Exception('Unsupported platform: $platform');
      }
    } catch (e) {
      log('Failed to search artists: $e');
      return [];
    }
  }

  // 获取歌手热门歌曲
  Future<List<Map<String, dynamic>>> getArtistHotSongs(
    String artistId, {
    int limit = 20,
  }) async {
    try {
      // 从歌手ID解析平台信息
      final parts = artistId.split('_');
      if (parts.length != 2) {
        throw Exception('Invalid artistId format');
      }

      final platform = parts[0];
      final realId = parts[1];

      switch (platform.toLowerCase()) {
        case 'qq':
          return await _scraperService.getQQMusicArtistSongs(realId, limit: limit);
        case 'netease':
          return await _scraperService.getNeteaseMusicArtistSongs(realId, limit: limit);
        case 'kugou':
          return await _scraperService.getKugouMusicArtistSongs(realId, limit: limit);
        default:
          throw Exception('Unsupported platform: $platform');
      }
    } catch (e) {
      log('Failed to get artist hot songs: $e');
      return [];
    }
  }

  // 获取歌手专辑
  Future<List<Map<String, dynamic>>> getArtistAlbums(
    String artistId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      // 从歌手ID解析平台信息
      final parts = artistId.split('_');
      if (parts.length != 2) {
        throw Exception('Invalid artistId format');
      }

      final platform = parts[0];
      final realId = parts[1];

      switch (platform.toLowerCase()) {
        case 'qq':
          return await _scraperService.getQQMusicArtistAlbums(realId, limit: limit, offset: offset);
        case 'netease':
          return await _scraperService.getNeteaseMusicArtistAlbums(realId, limit: limit, offset: offset);
        case 'kugou':
          return await _scraperService.getKugouMusicArtistAlbums(realId, limit: limit, offset: offset);
        default:
          throw Exception('Unsupported platform: $platform');
      }
    } catch (e) {
      log('Failed to get artist albums: $e');
      return [];
    }
  }

  // 清理资源
  void dispose() {
    _client.close();
  }
}