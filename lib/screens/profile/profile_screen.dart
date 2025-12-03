import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/models/booking.dart';
import 'package:l_ktv/models/user.dart';
import 'package:fl_chart/fl_chart.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.darkColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile header
            ProfileHeader(),
            
            // Stats grid
            StatsGrid(),
            
            // Function menu
            FunctionMenu(),
            
            // Consumption chart
            ConsumptionChart(),
            
            // Recent orders
            RecentOrdersSection(),
          ],
        ),
      ),
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        Positioned.fill(
          child: Image.network(
            'https://p3-doubao-search-sign.byteimg.com/tos-cn-i-qvj2lq49k0/ed428bf8d1cb47b5ac36c771de9ee905~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=oOc1M9ksyu9jc%2FcHPOdwH3veBYk%3D',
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
        SizedBox(
          height: 240,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Avatar
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFF2A2A2A),
                  shape: BoxShape.circle,
                  // border: Border.all(
                  //   color: Color(0xFF0A0A0A),
                  //   width: 4,
                  // ),
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              // Name and membership
              const Text(
                '艺术歌者',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '普通会员',
                  style: TextStyle(
                    color: Color(0xFFCCCCCC),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class StatsGrid extends StatelessWidget {
  const StatsGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        childAspectRatio: 1.2,
        children: [
          _buildStatItem('42', '历史点歌'),
          _buildStatItem('8', '预订次数'),
          _buildStatItem('168', '消费积分'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Container(
      decoration: AppTheme.glassEffect,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF999999),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class FunctionMenu extends StatelessWidget {
  const FunctionMenu({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.5,
        children: [
          _buildMenuItem(
            icon: Icons.history,
            title: '历史订单',
            subtitle: '查看预订记录',
            onTap: () {
              // Implement history orders
            },
          ),
          _buildMenuItem(
            icon: Icons.favorite_border,
            title: '我的收藏',
            subtitle: '收藏的歌曲',
            onTap: () {
              // Implement favorites
            },
          ),
          _buildMenuItem(
            icon: Icons.account_balance_wallet,
            title: '我的钱包',
            subtitle: '余额与优惠券',
            onTap: () {
              // Implement wallet
            },
          ),
          _buildMenuItem(
            icon: Icons.settings,
            title: '设置',
            subtitle: '账户与隐私',
            onTap: () {
              // Implement settings
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return MetalButton(
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFF2A2A2A),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF999999),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConsumptionChart extends StatelessWidget {
  const ConsumptionChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: AppTheme.glassEffect,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '消费统计',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                DropdownButton<String>(
                  value: '近6个月',
                  items: const [
                    DropdownMenuItem(
                      value: '近6个月',
                      child: Text('近6个月'),
                    ),
                    DropdownMenuItem(
                      value: '近12个月',
                      child: Text('近12个月'),
                    ),
                    DropdownMenuItem(
                      value: '全部',
                      child: Text('全部'),
                    ),
                  ],
                  onChanged: (value) {},
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  dropdownColor: const Color(0xFF1A1A1A),
                  icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF999999)),
                  underline: Container(
                    height: 1,
                    color: const Color(0xFF333333),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  groupsSpace: 16,
                  maxY: 800,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const style = TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 12,
                          );
                          Widget text;
                          switch (value.toInt()) {
                            case 0:
                              text = const Text('6月', style: style);
                              break;
                            case 1:
                              text = const Text('7月', style: style);
                              break;
                            case 2:
                              text = const Text('8月', style: style);
                              break;
                            case 3:
                              text = const Text('9月', style: style);
                              break;
                            case 4:
                              text = const Text('10月', style: style);
                              break;
                            case 5:
                              text = const Text('11月', style: style);
                              break;
                            default:
                              text = const Text('', style: style);
                              break;
                          }
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: text,
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const style = TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 12,
                          );
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              value.toInt().toString(),
                              style: style,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(
                      color: const Color(0xFF333333),
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: 398,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: 598,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 2,
                      barRods: [
                        BarChartRodData(
                          toY: 298,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 3,
                      barRods: [
                        BarChartRodData(
                          toY: 498,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 4,
                      barRods: [
                        BarChartRodData(
                          toY: 398,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 5,
                      barRods: [
                        BarChartRodData(
                          toY: 698,
                          color: Colors.white10,
                          // borderColor: Colors.white30,
                          // borderWidth: 1,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecentOrdersSection extends StatelessWidget {
  const RecentOrdersSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '最近订单',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  // Implement view all orders
                },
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
          const SizedBox(height: 16),
          Column(
            children: [
              _buildOrderItem(
                roomName: '豪华包厢',
                date: '2025年11月18日',
                time: '20:00-22:00',
                price: 398,
                status: '已完成',
              ),
              const SizedBox(height: 16),
              _buildOrderItem(
                roomName: '标准包厢',
                date: '2025年11月10日',
                time: '19:00-21:00',
                price: 298,
                status: '已完成',
              ),
              const SizedBox(height: 16),
              _buildOrderItem(
                roomName: '主题包厢',
                date: '2025年10月25日',
                time: '18:00-20:00',
                price: 498,
                status: '已完成',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem({
    required String roomName,
    required String date,
    required String time,
    required int price,
    required String status,
  }) {
    return Container(
      decoration: AppTheme.glassEffect,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roomName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$date $time',
                style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 14,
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
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                status,
                style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
