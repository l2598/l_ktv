import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:l_ktv/models/artist.dart';
import 'package:l_ktv/core/utils/pinyin_utils.dart';

class ScraperService {
  final http.Client _client;

  ScraperService({http.Client? client}) : _client = client ?? http.Client();

  // QQ音乐相关方法
  Future<List<Artist>> getQQMusicArtists({
    required int limit,
    required int offset,
  }) async {
    try {
      // 这里使用一个模拟的API，实际项目中需要替换为真实的API
      final url = 'https://api.example.com/qqmusic/artists?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseQQMusicArtists(data);
      } else {
        throw Exception('Failed to fetch QQ Music artists');
      }
    } catch (e) {
      log('Error fetching QQ Music artists: $e');
      return _getMockQQMusicArtists(limit);
    }
  }

  Future<Artist?> getQQMusicArtistDetail(String artistId) async {
    try {
      final url = 'https://api.example.com/qqmusic/artist/$artistId';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseQQMusicArtistDetail(data);
      } else {
        throw Exception('Failed to fetch QQ Music artist detail');
      }
    } catch (e) {
      log('Error fetching QQ Music artist detail: $e');
      return _getMockQQMusicArtistDetail(artistId);
    }
  }

  Future<List<Map<String, dynamic>>> getQQMusicArtistSongs(
    String artistId, {
    required int limit,
  }) async {
    try {
      final url = 'https://api.example.com/qqmusic/artist/$artistId/songs?limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseQQMusicArtistSongs(data);
      } else {
        throw Exception('Failed to fetch QQ Music artist songs');
      }
    } catch (e) {
      log('Error fetching QQ Music artist songs: $e');
      return _getMockArtistSongs('qq', artistId, limit);
    }
  }

  Future<List<Map<String, dynamic>>> getQQMusicArtistAlbums(
    String artistId, {
    required int limit,
    required int offset,
  }) async {
    try {
      final url = 'https://api.example.com/qqmusic/artist/$artistId/albums?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseQQMusicArtistAlbums(data);
      } else {
        throw Exception('Failed to fetch QQ Music artist albums');
      }
    } catch (e) {
      log('Error fetching QQ Music artist albums: $e');
      return _getMockArtistAlbums('qq', artistId, limit);
    }
  }

  Future<List<Artist>> searchQQMusicArtists(String keyword, {required int limit}) async {
    try {
      final url = 'https://api.example.com/qqmusic/search/artists?keyword=$keyword&limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseQQMusicArtists(data);
      } else {
        throw Exception('Failed to search QQ Music artists');
      }
    } catch (e) {
      log('Error searching QQ Music artists: $e');
      return _getMockSearchResults('qq', keyword, limit);
    }
  }

  // 网易云音乐相关方法
  Future<List<Artist>> getNeteaseMusicArtists({
    required int limit,
    required int offset,
  }) async {
    try {
      final url = 'https://api.example.com/netease/artists?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseNeteaseMusicArtists(data);
      } else {
        throw Exception('Failed to fetch Netease Music artists');
      }
    } catch (e) {
      log('Error fetching Netease Music artists: $e');
      return _getMockNeteaseMusicArtists(limit);
    }
  }

  Future<Artist?> getNeteaseMusicArtistDetail(String artistId) async {
    try {
      final url = 'https://api.example.com/netease/artist/$artistId';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseNeteaseMusicArtistDetail(data);
      } else {
        throw Exception('Failed to fetch Netease Music artist detail');
      }
    } catch (e) {
      log('Error fetching Netease Music artist detail: $e');
      return _getMockNeteaseMusicArtistDetail(artistId);
    }
  }

  Future<List<Map<String, dynamic>>> getNeteaseMusicArtistSongs(
    String artistId, {
    required int limit,
  }) async {
    try {
      final url = 'https://api.example.com/netease/artist/$artistId/songs?limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseNeteaseMusicArtistSongs(data);
      } else {
        throw Exception('Failed to fetch Netease Music artist songs');
      }
    } catch (e) {
      log('Error fetching Netease Music artist songs: $e');
      return _getMockArtistSongs('netease', artistId, limit);
    }
  }

  Future<List<Map<String, dynamic>>> getNeteaseMusicArtistAlbums(
    String artistId, {
    required int limit,
    required int offset,
  }) async {
    try {
      final url = 'https://api.example.com/netease/artist/$artistId/albums?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseNeteaseMusicArtistAlbums(data);
      } else {
        throw Exception('Failed to fetch Netease Music artist albums');
      }
    } catch (e) {
      log('Error fetching Netease Music artist albums: $e');
      return _getMockArtistAlbums('netease', artistId, limit);
    }
  }

  Future<List<Artist>> searchNeteaseMusicArtists(String keyword, {required int limit}) async {
    try {
      final url = 'https://api.example.com/netease/search/artists?keyword=$keyword&limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseNeteaseMusicArtists(data);
      } else {
        throw Exception('Failed to search Netease Music artists');
      }
    } catch (e) {
      log('Error searching Netease Music artists: $e');
      return _getMockSearchResults('netease', keyword, limit);
    }
  }

  // 酷狗音乐相关方法
  Future<List<Artist>> getKugouMusicArtists({
    required int limit,
    required int offset,
  }) async {
    try {
      final url = 'https://api.example.com/kugou/artists?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseKugouMusicArtists(data);
      } else {
        throw Exception('Failed to fetch Kugou Music artists');
      }
    } catch (e) {
      log('Error fetching Kugou Music artists: $e');
      return _getMockKugouMusicArtists(limit);
    }
  }

  Future<Artist?> getKugouMusicArtistDetail(String artistId) async {
    try {
      final url = 'https://api.example.com/kugou/artist/$artistId';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseKugouMusicArtistDetail(data);
      } else {
        throw Exception('Failed to fetch Kugou Music artist detail');
      }
    } catch (e) {
      log('Error fetching Kugou Music artist detail: $e');
      return _getMockKugouMusicArtistDetail(artistId);
    }
  }

  Future<List<Map<String, dynamic>>> getKugouMusicArtistSongs(
    String artistId, {
    required int limit,
  }) async {
    try {
      final url = 'https://api.example.com/kugou/artist/$artistId/songs?limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseKugouMusicArtistSongs(data);
      } else {
        throw Exception('Failed to fetch Kugou Music artist songs');
      }
    } catch (e) {
      log('Error fetching Kugou Music artist songs: $e');
      return _getMockArtistSongs('kugou', artistId, limit);
    }
  }

  Future<List<Map<String, dynamic>>> getKugouMusicArtistAlbums(
    String artistId, {
    required int limit,
    required int offset,
  }) async {
    try {
      final url = 'https://api.example.com/kugou/artist/$artistId/albums?limit=$limit&offset=$offset';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseKugouMusicArtistAlbums(data);
      } else {
        throw Exception('Failed to fetch Kugou Music artist albums');
      }
    } catch (e) {
      log('Error fetching Kugou Music artist albums: $e');
      return _getMockArtistAlbums('kugou', artistId, limit);
    }
  }

  Future<List<Artist>> searchKugouMusicArtists(String keyword, {required int limit}) async {
    try {
      final url = 'https://api.example.com/kugou/search/artists?keyword=$keyword&limit=$limit';
      final response = await _client.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseKugouMusicArtists(data);
      } else {
        throw Exception('Failed to search Kugou Music artists');
      }
    } catch (e) {
      log('Error searching Kugou Music artists: $e');
      return _getMockSearchResults('kugou', keyword, limit);
    }
  }

  // 解析方法（这些方法在实际项目中需要根据真实API响应格式进行实现）
  List<Artist> _parseQQMusicArtists(dynamic data) {
    return []; // 实际项目中实现
  }

  Artist _parseQQMusicArtistDetail(dynamic data) {
    return _getMockQQMusicArtistDetail('0'); // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseQQMusicArtistSongs(dynamic data) {
    return []; // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseQQMusicArtistAlbums(dynamic data) {
    return []; // 实际项目中实现
  }

  List<Artist> _parseNeteaseMusicArtists(dynamic data) {
    return []; // 实际项目中实现
  }

  Artist _parseNeteaseMusicArtistDetail(dynamic data) {
    return _getMockNeteaseMusicArtistDetail('0'); // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseNeteaseMusicArtistSongs(dynamic data) {
    return []; // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseNeteaseMusicArtistAlbums(dynamic data) {
    return []; // 实际项目中实现
  }

  List<Artist> _parseKugouMusicArtists(dynamic data) {
    return []; // 实际项目中实现
  }

  Artist _parseKugouMusicArtistDetail(dynamic data) {
    return _getMockKugouMusicArtistDetail('0'); // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseKugouMusicArtistSongs(dynamic data) {
    return []; // 实际项目中实现
  }

  List<Map<String, dynamic>> _parseKugouMusicArtistAlbums(dynamic data) {
    return []; // 实际项目中实现
  }

  // Mock数据方法
  List<Artist> _getMockQQMusicArtists(int limit) {
    return _getMockArtists('qq', limit);
  }

  List<Artist> _getMockNeteaseMusicArtists(int limit) {
    return _getMockArtists('netease', limit);
  }

  List<Artist> _getMockKugouMusicArtists(int limit) {
    return _getMockArtists('kugou', limit);
  }

  List<Artist> _getMockArtists(String platform, int limit) {
    final mockArtists = [
      {
        'id': '1',
        'name': '周杰伦',
        'avatar': 'https://example.com/jay.jpg',
        'bio': '华语流行乐男歌手、音乐人、演员、导演',
        'gender': '男',
        'birthplace': '台湾省新北市',
        'birthday': '1979-01-18',
        'constellation': '摩羯座',
        'nationality': '中国',
        'height': '175cm',
        'weight': '65kg',
        'bloodType': 'O型',
        'agency': '杰威尔音乐有限公司',
        'debutYear': '2000',
      },
      {
        'id': '2',
        'name': '陈奕迅',
        'avatar': 'https://example.com/eason.jpg',
        'bio': '华语流行乐男歌手、演员',
        'gender': '男',
        'birthplace': '香港',
        'birthday': '1974-07-27',
        'constellation': '狮子座',
        'nationality': '中国',
        'height': '173cm',
        'weight': '68kg',
        'bloodType': 'A型',
        'agency': '环球唱片',
        'debutYear': '1995',
      },
      {
        'id': '3',
        'name': '张惠妹',
        'avatar': 'https://example.com/amei.jpg',
        'bio': '华语流行乐女歌手',
        'gender': '女',
        'birthplace': '台湾省台东县',
        'birthday': '1972-08-09',
        'constellation': '狮子座',
        'nationality': '中国',
        'height': '158cm',
        'weight': '48kg',
        'bloodType': 'O型',
        'agency': '环球唱片',
        'debutYear': '1996',
      },
      {
        'id': '4',
        'name': 'Taylor Swift',
        'avatar': 'https://example.com/taylor.jpg',
        'bio': '美国女歌手、词曲作者、音乐制作人、演员',
        'gender': '女',
        'birthplace': '美国宾夕法尼亚州',
        'birthday': '1989-12-13',
        'constellation': '射手座',
        'nationality': '美国',
        'height': '180cm',
        'weight': '56kg',
        'bloodType': 'B型',
        'agency': 'Republic Records',
        'debutYear': '2006',
      },
      {
        'id': '5',
        'name': '林俊杰',
        'avatar': 'https://example.com/jj.jpg',
        'bio': '华语流行乐男歌手、音乐人、演员',
        'gender': '男',
        'birthplace': '新加坡',
        'birthday': '1981-03-27',
        'constellation': '白羊座',
        'nationality': '新加坡',
        'height': '172cm',
        'weight': '60kg',
        'bloodType': 'O型',
        'agency': '华纳音乐',
        'debutYear': '2003',
      },
    ];

    return mockArtists.take(limit).map((artist) {
      final name = artist['name'] as String;
      return Artist(
        id: '${platform}_${artist['id']}',
        name: name,
        avatar: artist['avatar'] as String,
        bio: artist['bio'] as String,
        gender: artist['gender'] as String,
        birthplace: artist['birthplace'] as String,
        birthday: artist['birthday'] as String,
        constellation: artist['constellation'] as String,
        nationality: artist['nationality'] as String,
        height: artist['height'] as String,
        weight: artist['weight'] as String,
        bloodType: artist['bloodType'] as String,
        agency: artist['agency'] as String,
        debutYear: artist['debutYear'] as String,
        musicPlatform: platform,
        pinyin: PinyinUtils.getPinyin(name),
        firstLetter: PinyinUtils.getFirstLetter(name),
      );
    }).toList();
  }

  Artist _getMockQQMusicArtistDetail(String artistId) {
    return _getMockArtistDetail('qq', artistId);
  }

  Artist _getMockNeteaseMusicArtistDetail(String artistId) {
    return _getMockArtistDetail('netease', artistId);
  }

  Artist _getMockKugouMusicArtistDetail(String artistId) {
    return _getMockArtistDetail('kugou', artistId);
  }

  Artist _getMockArtistDetail(String platform, String artistId) {
    final mockDetails = {
      '1': {
        'name': '周杰伦',
        'avatar': 'https://example.com/jay.jpg',
        'bio': '周杰伦（Jay Chou），1979年1月18日出生于台湾省新北市，华语流行乐男歌手、音乐人、演员、导演、编剧，毕业于淡江中学。2000年发行首张个人专辑《Jay》。2001年发行的专辑《范特西》奠定其融合中西方音乐的风格。2002年举行“The One”世界巡回演唱会。2003年成为美国《时代周刊》封面人物。2004年获得世界音乐大奖中国区最畅销艺人奖。2005年凭借动作片《头文字D》获得台湾电影金马奖、香港电影金像奖最佳新人奖。2006年起连续三年获得世界音乐大奖中国区最畅销艺人奖。2007年自编自导的文艺片《不能说的秘密》获得台湾电影金马奖年度台湾杰出电影奖。',
        'gender': '男',
        'birthplace': '台湾省新北市',
        'birthday': '1979-01-18',
        'constellation': '摩羯座',
        'nationality': '中国',
        'height': '175cm',
        'weight': '65kg',
        'bloodType': 'O型',
        'agency': '杰威尔音乐有限公司',
        'debutYear': '2000',
      },
    };

    final detail = mockDetails[artistId] ?? mockDetails['1']!;
    final name = detail['name'] as String;

    return Artist(
      id: '${platform}_$artistId',
      name: name,
      avatar: detail['avatar'] as String,
      bio: detail['bio'] as String,
      gender: detail['gender'] as String,
      birthplace: detail['birthplace'] as String,
      birthday: detail['birthday'] as String,
      constellation: detail['constellation'] as String,
      nationality: detail['nationality'] as String,
      height: detail['height'] as String,
      weight: detail['weight'] as String,
      bloodType: detail['bloodType'] as String,
      agency: detail['agency'] as String,
      debutYear: detail['debutYear'] as String,
      musicPlatform: platform,
      pinyin: PinyinUtils.getPinyin(name),
      firstLetter: PinyinUtils.getFirstLetter(name),
    );
  }

  List<Map<String, dynamic>> _getMockArtistSongs(String platform, String artistId, int limit) {
    final mockSongs = [
      {
        'id': '${platform}_song_1',
        'title': '晴天',
        'artist': '周杰伦',
        'album': '叶惠美',
        'duration': 263000,
        'cover': 'https://example.com/晴天.jpg',
      },
      {
        'id': '${platform}_song_2',
        'title': '七里香',
        'artist': '周杰伦',
        'album': '七里香',
        'duration': 356000,
        'cover': 'https://example.com/七里香.jpg',
      },
      {
        'id': '${platform}_song_3',
        'title': '青花瓷',
        'artist': '周杰伦',
        'album': '我很忙',
        'duration': 305000,
        'cover': 'https://example.com/青花瓷.jpg',
      },
      {
        'id': '${platform}_song_4',
        'title': '双截棍',
        'artist': '周杰伦',
        'album': '范特西',
        'duration': 241000,
        'cover': 'https://example.com/双截棍.jpg',
      },
      {
        'id': '${platform}_song_5',
        'title': '稻香',
        'artist': '周杰伦',
        'album': '魔杰座',
        'duration': 334000,
        'cover': 'https://example.com/稻香.jpg',
      },
    ];

    return mockSongs.take(limit).toList();
  }

  List<Map<String, dynamic>> _getMockArtistAlbums(String platform, String artistId, int limit) {
    final mockAlbums = [
      {
        'id': '${platform}_album_1',
        'title': '叶惠美',
        'artist': '周杰伦',
        'releaseDate': '2003-07-31',
        'cover': 'https://example.com/叶惠美.jpg',
        'songCount': 11,
      },
      {
        'id': '${platform}_album_2',
        'title': '七里香',
        'artist': '周杰伦',
        'releaseDate': '2004-08-03',
        'cover': 'https://example.com/七里香.jpg',
        'songCount': 10,
      },
      {
        'id': '${platform}_album_3',
        'title': '我很忙',
        'artist': '周杰伦',
        'releaseDate': '2007-11-02',
        'cover': 'https://example.com/我很忙.jpg',
        'songCount': 10,
      },
      {
        'id': '${platform}_album_4',
        'title': '范特西',
        'artist': '周杰伦',
        'releaseDate': '2001-09-14',
        'cover': 'https://example.com/范特西.jpg',
        'songCount': 10,
      },
      {
        'id': '${platform}_album_5',
        'title': '魔杰座',
        'artist': '周杰伦',
        'releaseDate': '2008-10-15',
        'cover': 'https://example.com/魔杰座.jpg',
        'songCount': 11,
      },
    ];

    return mockAlbums.take(limit).toList();
  }

  List<Artist> _getMockSearchResults(String platform, String keyword, int limit) {
    final allArtists = _getMockArtists(platform, 20);
    final results = allArtists.where((artist) {
      return artist.name.toLowerCase().contains(keyword.toLowerCase()) ||
             artist.pinyin?.toLowerCase().contains(keyword.toLowerCase()) == true;
    }).take(limit).toList();

    return results.isNotEmpty ? results : _getMockArtists(platform, limit);
  }

  // 清理资源
  void dispose() {
    _client.close();
  }
}