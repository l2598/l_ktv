/// 本地视频扫描页面
/// 用于扫描本地磁盘上指定目录的视频文件并加入点歌

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/services/local_video_scanner_service.dart';
import 'package:l_ktv/providers/playlist_provider.dart';

class LocalVideoScannerScreen extends StatefulWidget {
  const LocalVideoScannerScreen({super.key});

  @override
  State<LocalVideoScannerScreen> createState() => _LocalVideoScannerScreenState();
}

class _LocalVideoScannerScreenState extends State<LocalVideoScannerScreen> {
  final LocalVideoScannerService _scannerService = LocalVideoScannerService();
  List<Song> _scannedVideos = [];
  bool _isScanning = false;
  double _scanProgress = 0.0;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    // 默认扫描默认视频目录
    _scanDefaultDirectory();
  }

  Future<void> _scanDefaultDirectory() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '正在扫描默认视频目录...';
    });

    try {
      final videos = await _scannerService.scanDirectoryWithProgress(
        await _getDefaultDirectoryPath(),
        (progress) {
          setState(() {
            _scanProgress = progress;
            _scanStatus = '正在扫描... ${(progress * 100).toInt()}%';
          });
        },
      );

      setState(() {
        _scannedVideos = videos;
        _isScanning = false;
        _scanStatus = '扫描完成，找到 ${videos.length} 个视频文件';
      });
    } catch (e) {
      setState(() {
        _isScanning = false;
        _scanStatus = '扫描失败: $e';
      });
    }
  }

  Future<void> _selectDirectoryAndScan() async {
    // 在实际应用中，这里应该使用文件选择器让用户选择目录
    // 由于我们在模拟环境中，所以这里直接扫描默认目录
    await _scanDefaultDirectory();
  }

  Future<String> _getDefaultDirectoryPath() async {
    // 返回默认视频目录路径
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Movies';
    } else if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else if (Platform.isWindows) {
      return '${Platform.environment['USERPROFILE']}\\Videos';
    } else if (Platform.isMacOS) {
      return '${Platform.environment['HOME']}/Movies';
    } else if (Platform.isLinux) {
      return '${Platform.environment['HOME']}/Videos';
    } else {
      return '.';
    }
  }

  void _addToPlaylist(Song song) {
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    playlistProvider.addSongToPlaylist(1, song.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已添加到点歌列表: ${song.title}')),
    );
  }

  void _addToPlaylistAll() {
    if (_scannedVideos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有可添加的视频文件')),
      );
      return;
    }

    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    for (final song in _scannedVideos) {
      playlistProvider.addSongToPlaylist(1, song.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已添加 ${_scannedVideos.length} 个视频到点歌列表')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('本地视频扫描'),
        backgroundColor: AppTheme.darkTheme.scaffoldBackgroundColor,
      ),
      body: Container(
        color: AppTheme.darkTheme.scaffoldBackgroundColor,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 扫描控制区域
            Card(
              color: const Color(0xFF333333),
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _scanStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isScanning)
                      LinearProgressIndicator(
                        value: _scanProgress,
                        backgroundColor: Colors.white30,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MetalButton(
                          onPressed: () => _selectDirectoryAndScan(),
                          disabled: _isScanning,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                          child: const Text(
                            '选择目录扫描',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        MetalButton(
                          onPressed: () => _scanDefaultDirectory(),
                          disabled: _isScanning,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                          child: const Text(
                            '扫描默认目录',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_scannedVideos.isNotEmpty)
                      const SizedBox(height: 16),
                    if (_scannedVideos.isNotEmpty)
                      MetalButton(
                        onPressed: () => _addToPlaylistAll(),
                        disabled: _isScanning,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '添加全部到点歌列表 (${_scannedVideos.length})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 扫描结果列表
            Expanded(
              child: _isScanning
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : _scannedVideos.isEmpty
                      ? const Center(
                          child: Text(
                            '没有找到视频文件',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _scannedVideos.length,
                          itemBuilder: (context, index) {
                            final song = _scannedVideos[index];
                            return Card(
                              color: const Color(0xFF333333),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(
                                  song.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Text(
                                  '本地视频 - ${song.videoUrl}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => _addToPlaylist(song),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}