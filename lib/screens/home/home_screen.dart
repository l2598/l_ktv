import 'package:flutter/material.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/components/common/infinite_scroll_tags.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/components/common/status_indicator.dart';
import 'package:l_ktv/components/common/waterfall_layout.dart';
import 'package:l_ktv/models/booking.dart';
import 'package:l_ktv/models/song.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HomeBanner(),
            const InfiniteScrollTags(
              tags: [
                '爵士经典',
                '摇滚传奇',
                '流行金曲',
                '灵魂蓝调',
                '古典跨界',
                '民谣故事',
                '电子律动'
              ],
            ),
            const SectionTitle(title: '热门推荐'),
            WaterfallLayout(items: _getHotRecommendationItems()),
            // const AISection(),
            // const RecentBookingsSection(),
          ],
        ),
      ),
    );
  }

  List<WaterfallItem> _getHotRecommendationItems() {
    return [
      // WaterfallItem(
      //   id: '1',
      //   title: '爵士经典',
      //   imageUrl: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
      // ),
      WaterfallItem(
        id: '2',
        title: '摇滚传奇',
        imageUrl: 'https://p3-doubao-search-sign.byteimg.com/tos-cn-i-be4g95zd3a/989173935175893013~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=XeL5rniM3IOlx60obwI55kgHMME%3D',
      ),
      WaterfallItem(
        id: '3',
        title: '流行金曲',
        imageUrl: 'https://p26-doubao-search-sign.byteimg.com/labis/1df5c4d728fe813c4e45e59b7d5a5510~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=e2aiDWmBK0pQJs6ot00Dc3NtxBk%3D',
      ),
      // WaterfallItem(
      //   id: '4',
      //   title: '灵魂蓝调',
      //   imageUrl: 'https://p3-doubao-search-sign.byteimg.com/tos-cn-i-be4g95zd3a/921675852651429924~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=aaiw36RWBLVHXitRZ9SKIRXDcfg%3D',
      // ),
      WaterfallItem(
        id: '5',
        title: '现场体验',
        imageUrl: 'https://p3-doubao-search-sign.byteimg.com/tos-cn-i-qvj2lq49k0/ed428bf8d1cb47b5ac36c771de9ee905~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=oOc1M9ksyu9jc%2FcHPOdwH3veBYk%3D',
      ),
      // WaterfallItem(
      //   id: '6',
      //   title: '豪华包厢',
      //   imageUrl: 'https://p26-doubao-search-sign.byteimg.com/labis/2d5e07aee17bfe580463b7cd8776eb9b~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=Mj0v4lzMyavI7uq4ftG%2B8R2N%2F7c%3D',
      // ),
      // WaterfallItem(
      //   id: '7',
      //   title: '主题包厢',
      //   imageUrl: 'https://p26-doubao-search-sign.byteimg.com/labis/5d6d5f2a3afbbf9c82f8eeb5c748242e~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=Z%2FL9bmXI8SG6DhaJLECkNPXx3d0%3D',
      // ),
      WaterfallItem(
        id: '8',
        title: 'VIP体验',
        imageUrl: 'https://p26-doubao-search-sign.byteimg.com/labis/1f832045bb45df6219b5798303a95f7b~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=mmR55BVzPcNEOI0wE3k72ZRGP%2Bo%3D',
      ),
    ];
  }
}

class HomeBanner extends StatelessWidget {
  const HomeBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        Positioned.fill(
          child: Image.network(
            'https://p26-doubao-search-sign.byteimg.com/labis/8139f4bfaf743b201dc0726492ad54f0~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=JUT3FC7eqR%2BW2spyQNpiJpRobBk%3D',
            fit: BoxFit.cover,
            color: Colors.black54,
            colorBlendMode: BlendMode.darken,
          ),
        ),
        // Gradient overlay
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black87,
                  Colors.transparent,
                  Colors.black87,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.3, 1.0],
              ),
            ),
          ),
        ),
        // Content
        const SizedBox(
          // height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 64),
              // const StatusIndicatorWithText(
              //   isActive: true,
              //   text: '系统已就绪',
              // ),
              SizedBox(height: 24),
              // const Text(
              //   'L',
              //   style: TextStyle(
              //     fontSize: 64,
              //     fontWeight: FontWeight.bold,
              //     color: Colors.white,
              //   ),
              // ),
              SizedBox(height: 16),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  '艺术与音乐的完美融合，重新定义您的K歌体验',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFFCCCCCC),
                  ),
                ),
              ),
              SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                // children: [
                //   MetalButton(
                //     onPressed: () {
                //       Navigator.pushNamed(context, '/songs');
                //     },
                //     child: const MetalButtonText(text: '开始点歌'),
                //   ),
                //   const SizedBox(width: 16),
                //   MetalButton(
                //     onPressed: () {
                //       Navigator.pushNamed(context, '/bookings');
                //     },
                //     child: const MetalButtonText(text: '预订包厢'),
                //   ),
                // ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final bool showViewAll;
  final VoidCallback? onViewAllPressed;

  const SectionTitle({
    Key? key,
    required this.title,
    this.showViewAll = true,
    this.onViewAllPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (showViewAll)
            TextButton(
              onPressed: onViewAllPressed,
              child: const Text(
                '查看全部',
                style: TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/**
class AISection extends StatelessWidget {
  const AISection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF333333),
                  ),
                ),
                child: const StatusIndicatorWithText(
                  isActive: true,
                  text: 'AI推荐',
                ),
              ),
              // const SizedBox(width: 16),
              // const Text(
              //   '为你精选',
              //   style: TextStyle(
              //     fontSize: 20,
              //     fontWeight: FontWeight.bold,
              //     color: Colors.white,
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Current playing
              Expanded(
                child: Container(
                  decoration: AppTheme.glassEffect,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Album cover
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              color: Colors.black54,
                              colorBlendMode: BlendMode.darken,
                            ),
                          ),
                          // Vinyl record animation
                          Positioned(
                            bottom: -20,
                            right: -20,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: const BoxDecoration(
                                color: Color(0xFF2A2A2A),
                                shape: BoxShape.circle,
                                // border: Border.all(
                                //   color: Color(0xFF0A0A0A),
                                //   width: 4,
                                // ),
                              ),
                              child: const VinylRecordAnimation(),
                            ),
                          ),
                        ],
                      ),
                      // const SizedBox(width: 16),
                      // Song info and controls
                      // Expanded(
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       const Text(
                      //         'Fly Me To The Moon',
                      //         style: TextStyle(
                      //           fontSize: 18,
                      //           fontWeight: FontWeight.bold,
                      //           color: Colors.white,
                      //         ),
                      //       ),
                      //       const SizedBox(height: 4),
                      //       const Text(
                      //         'Frank Sinatra',
                      //         style: TextStyle(
                      //           fontSize: 14,
                      //           color: Color(0xFF999999),
                      //         ),
                      //       ),
                      //       const SizedBox(height: 16),
                      //       // Progress bar
                      //       const LinearProgressIndicator(
                      //         value: 0.33,
                      //         backgroundColor: Color(0xFF333333),
                      //         color: Colors.white,
                      //         // height: 2,
                      //       ),
                      //       const SizedBox(height: 8),
                      //       const Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             '1:23',
                      //             style: TextStyle(
                      //               fontSize: 12,
                      //               color: Color(0xFF666666),
                      //             ),
                      //           ),
                      //           Text(
                      //             '3:45',
                      //             style: TextStyle(
                      //               fontSize: 12,
                      //               color: Color(0xFF666666),
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //       const SizedBox(height: 16),
                      //       // Controls
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         children: [
                      //           IconButton(
                      //             icon: const Icon(Icons.skip_previous),
                      //             color: const Color(0xFF999999),
                      //             onPressed: () {},
                      //           ),
                      //           IconButton(
                      //             icon: const Icon(Icons.fast_rewind),
                      //             color: const Color(0xFF999999),
                      //             onPressed: () {},
                      //           ),
                      //           MetalButton(
                      //             onPressed: () {},
                      //             padding: EdgeInsets.zero,
                      //             child: const SizedBox(
                      //               width: 40,
                      //               height: 40,
                      //               child: Icon(
                      //                 Icons.pause,
                      //                 color: Colors.white,
                      //               ),
                      //             ),
                      //           ),
                      //           IconButton(
                      //             icon: const Icon(Icons.fast_forward),
                      //             color: const Color(0xFF999999),
                      //             onPressed: () {},
                      //           ),
                      //           IconButton(
                      //             icon: const Icon(Icons.skip_next),
                      //             color: const Color(0xFF999999),
                      //             onPressed: () {},
                      //           ),
                      //         ],
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
 
*/

class VinylRecordAnimation extends StatefulWidget {
  const VinylRecordAnimation({Key? key}) : super(key: key);

  @override
  _VinylRecordAnimationState createState() => _VinylRecordAnimationState();
}

class _VinylRecordAnimationState extends State<VinylRecordAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFF111111),
          shape: BoxShape.circle,
        ),
        child: Stack(
          children: [
            // Center dot
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            // Lines
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: double.infinity,
                  height: 1,
                  color: Colors.white10,
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Transform.rotate(
                  angle: 3.1416 / 2,
                  child: Container(
                    width: double.infinity,
                    height: 1,
                    color: Colors.white10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/**
class RecentBookingsSection extends StatelessWidget {
  const RecentBookingsSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: '最近预订',
            onViewAllPressed: null,
          ),
          Container(
            decoration: AppTheme.glassEffect,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildBookingItem(
                  roomName: '豪华包厢',
                  date: '2025年11月18日',
                  time: '20:00-22:00',
                  price: 398,
                  status: '已完成',
                ),
                const Divider(
                  color: Color(0xFF333333),
                  height: 32,
                ),
                _buildBookingItem(
                  roomName: '标准包厢',
                  date: '2025年11月25日',
                  time: '19:00-21:00',
                  price: 298,
                  status: '已预订',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingItem({
    required String roomName,
    required String date,
    required String time,
    required int price,
    required String status,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              roomName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$date $time',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF999999),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '¥$price',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              status,
              style: TextStyle(
                fontSize: 14,
                color: status == '已完成' ? Color(0xFF999999) : Color(0xFF4CAF50),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
 */