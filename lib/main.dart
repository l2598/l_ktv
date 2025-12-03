import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/screens/home/home_screen.dart';
import 'package:l_ktv/screens/song/song_screen.dart';
import 'package:l_ktv/screens/profile/profile_screen.dart';
import 'package:l_ktv/screens/playlist/playlist_screen.dart';
import 'package:l_ktv/screens/favorite/favorite_screen.dart';
import 'package:l_ktv/screens/artist/artist_screen.dart';
import 'package:l_ktv/screens/local_video/local_video_scanner_screen.dart';
import 'package:l_ktv/widgets/player_bar.dart';
import 'package:l_ktv/widgets/hdmi_cast_button.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/cast/cast_manager.dart';
import 'package:l_ktv/widgets/cast_button.dart';
import 'package:l_ktv/providers/playlist_provider.dart';
import 'package:l_ktv/providers/media_provider.dart';
import 'package:l_ktv/providers/room_provider.dart';
import 'package:l_ktv/providers/cast_provider.dart';
import 'package:l_ktv/providers/artist_provider.dart';
import 'package:l_ktv/core/services/artist_service.dart';
import 'package:l_ktv/core/services/database_service.dart';
import 'package:l_ktv/core/services/scraper_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化投屏服务
  await CastManager().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
        ChangeNotifierProvider(create: (_) => MediaProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => CastProvider()),
        ChangeNotifierProvider(create: (_) => ArtistProvider(ArtistService(scraperService: ScraperService()), DatabaseService())),
      ],
      
      child: MaterialApp(
        title: 'L KTV',
        theme: AppTheme.darkTheme,
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _isPlaying = true;
  late Song _currentSong;

  @override
  void initState() {
    super.initState();
    _currentSong = Song(
      id: '1',
      title: 'Fly Me To The Moon',
      artist: 'Frank Sinatra',
      albumCover:
          'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
      audioUrl: '',
      videoUrl: 'https://example.com/video/sample.mp4',
      duration: const Duration(minutes: 3, seconds: 45),
    );

    // 初始化房间状态和投屏服务
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roomProvider = Provider.of<RoomProvider>(context, listen: false);
      roomProvider.initialize();

      final castProvider = Provider.of<CastProvider>(context, listen: false);
      castProvider.initialize();
    });
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const SongScreen(),
    const PlaylistScreen(),
    const FavoriteScreen(),
    const ArtistScreen(),
    // const BookingScreen(),
    const ProfileScreen(),
    // const CreateRoomScreen(),
    // const JoinRoomScreen(),
    const LocalVideoScannerScreen(),
  ];

  final List<String> _titles = [
    '首页',
    '点歌',
    '歌单',
    '收藏',
    '歌手',
    // '预订',
    '我的',
    '创建房间',
    '加入房间',
    '本地视频',
  ];

  final List<IconData> _icons = [
    Icons.home,
    Icons.music_note,
    Icons.playlist_play,
    Icons.favorite,
    Icons.person_pin,
    // Icons.calendar_today,
    Icons.person,
    Icons.add_box,
    Icons.qr_code_scanner,
    Icons.video_library,
  ];

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _playPrevious() {
    // Implement play previous song
  }

  void _playNext() {
    // Implement play next song
  }

  @override
  void dispose() {
    CastManager().dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkColor,
      body: Stack(
        children: [
          // 主内容区域
          Positioned.fill(
            left: 80, // 左侧导航栏宽度
            bottom: 110, // 底部播放栏和导航栏高度
            child: _screens[_currentIndex],
          ),

          // 左侧导航栏
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 80,
            child: Container(
              color: const Color(0xFF1A1A1A),
              child: Column(
                children: [
                  // 用户头像
                  Container(
                    padding: const EdgeInsets.only(top: 20, bottom: 30),
                    child: const Column(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage: NetworkImage(
                            'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '我的KTV',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 导航菜单
                  Expanded(
                    child: ListView.builder(
                      itemCount: _titles.length,
                      itemBuilder: (context, index) {
                        final isSelected = _currentIndex == index;
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFE57373)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    _icons[index],
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF999999),
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _currentIndex = index;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _titles[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF999999),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // 底部设置按钮
                  Container(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: IconButton(
                      icon: const Icon(
                        Icons.settings,
                        color: Color(0xFF999999),
                        size: 24,
                      ),
                      onPressed: () {
                        // 打开设置
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 顶部操作栏
          Positioned(
            left: 80,
            top: 0,
            right: 0,
            height: 60,
            child: Container(
              color: const Color(0xFF1A1A1A),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _titles[_currentIndex],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: Color(0xFF999999),
                          size: 20,
                        ),
                        onPressed: () {
                          // 打开搜索
                        },
                      ),
                      const SizedBox(width: 16),
                      const CastButton(),
                      const SizedBox(width: 16),
                      HDMICastButton(
                        currentSong: _currentSong,
                        size: 20,
                        color: const Color(0xFF999999),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(
                          Icons.notifications,
                          color: Color(0xFF999999),
                          size: 20,
                        ),
                        onPressed: () {
                          // 打开通知
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 底部播放控制栏
          Positioned(
            left: 80,
            right: 0,
            bottom: 0, // 底部导航栏高度
            height: 60,
            child: PlayerBar(
              currentSong: _currentSong,
              isPlaying: _isPlaying,
              onPlayPause: _togglePlayPause,
              onPrevious: _playPrevious,
              onNext: _playNext,
            ),
          ),

          // 底部功能栏
          // Positioned(
          //   left: 80,
          //   right: 0,
          //   bottom: 0,
          //   height: 50,
          //   child: Container(
          //     color: const Color(0xFF1A1A1A),
          //     padding: const EdgeInsets.symmetric(horizontal: 20),
          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.spaceAround,
          //       children: [
          //         TextButton(
          //           onPressed: () {
          //             // 清空列表
          //           },
          //           child: const Text(
          //             '清空',
          //             style: TextStyle(
          //               color: Color(0xFF999999),
          //               fontSize: 14,
          //             ),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: () {
          //             // 切歌
          //           },
          //           child: const Text(
          //             '切歌',
          //             style: TextStyle(
          //               color: Color(0xFF999999),
          //               fontSize: 14,
          //             ),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: () {
          //             // 原唱
          //           },
          //           child: const Text(
          //             '原唱',
          //             style: TextStyle(
          //               color: Color(0xFF999999),
          //               fontSize: 14,
          //             ),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: () {
          //             // 伴唱
          //           },
          //           child: const Text(
          //             '伴唱',
          //             style: TextStyle(
          //               color: Color(0xFF999999),
          //               fontSize: 14,
          //             ),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: () {
          //             // 音效
          //           },
          //           child: const Text(
          //             '音效',
          //             style: TextStyle(
          //               color: Color(0xFF999999),
          //               fontSize: 14,
          //             ),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
