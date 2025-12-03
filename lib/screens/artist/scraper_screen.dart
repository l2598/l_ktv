import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:l_ktv/providers/artist_provider.dart';

class ScraperScreen extends StatefulWidget {
  const ScraperScreen({Key? key}) : super(key: key);

  @override
  State<ScraperScreen> createState() => _ScraperScreenState();
}

class _ScraperScreenState extends State<ScraperScreen> {
  String _selectedPlatform = 'qq';
  int _crawlCount = 20;
  bool _isCrawling = false;
  int _progress = 0;

  final List<Map<String, String>> _platforms = [
    {'value': 'qq', 'label': 'QQ音乐'},
    {'value': 'netease', 'label': '网易云音乐'},
    {'value': 'kugou', 'label': '酷狗音乐'},
  ];

  final List<int> _countOptions = [10, 20, 50, 100, 200];

  Future<void> _startCrawling() async {
    setState(() {
      _isCrawling = true;
      _progress = 0;
    });

    try {
      final artistProvider = Provider.of<ArtistProvider>(context, listen: false);
      
      // 模拟进度更新
      final progressTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
        setState(() {
          _progress += 5;
          if (_progress >= 100) {
            _progress = 100;
            timer.cancel();
          }
        });
      });

      // 执行爬取
      await artistProvider.fetchArtistsFromNetwork(
        platform: _selectedPlatform,
        limit: _crawlCount,
        offset: 0,
      );

      // 取消进度定时器
      progressTimer.cancel();
      setState(() {
        _progress = 100;
      });

      // 显示成功消息
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('成功从${_getPlatformLabel(_selectedPlatform)}爬取了$_crawlCount位歌手'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('爬取失败: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      setState(() {
        _isCrawling = false;
      });
    }
  }

  String _getPlatformLabel(String value) {
    final platform = _platforms.firstWhere((p) => p['value'] == value, orElse: () => {'label': '未知平台'});
    return platform['label']!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('歌手数据爬取'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 数据源选择
            const Text(
              '选择数据源',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.black26,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonFormField<String>(
                initialValue: _selectedPlatform,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _platforms.map((platform) {
                  return DropdownMenuItem<String>(
                    value: platform['value'],
                    child: Text(platform['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedPlatform = value;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 24),

            // 爬取数量选择
            const Text(
              '爬取数量',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _countOptions.map((count) {
                final isSelected = _crawlCount == count;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _crawlCount = count;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.red : Colors.white,
                      border: Border.all(
                        color: isSelected ? Colors.red : Colors.black26,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected ? Colors.white : Colors.black54,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // 爬取按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCrawling ? null : _startCrawling,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isCrawling
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        '开始爬取',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // 进度条
            if (_isCrawling)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '爬取进度',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _progress / 100,
                    backgroundColor: Colors.black12,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_progress%',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 32),

            // 说明信息
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '说明',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. 爬取的数据将保存在本地数据库中\n'
                    '2. 爬取过程中请保持网络连接\n'
                    '3. 爬取数量越多，所需时间越长\n'
                    '4. 重复爬取相同歌手会自动更新信息',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      height: 1.6,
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