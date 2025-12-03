/// 视频播放器组件
/// 支持视频播放、暂停和音轨切换功能

import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:l_ktv/core/services/media_player_service.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final double width;
  final double height;
  final bool autoPlay;
  final bool looping;
  final VoidCallback? onVideoEnd;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    required this.width,
    required this.height,
    this.autoPlay = false,
    this.looping = false,
    this.onVideoEnd,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  final MediaPlayerService _playerService = MediaPlayerService();
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _isInitialized = false;
  List<dynamic> _audioTracks = [];
  int _currentAudioTrackIndex = -1;
  bool _showAudioTracks = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await _playerService.initialize();
      
      // 监听播放状态变化
      _playerService.player?.stream.completed.listen((event) {
        if (event) {
          widget.onVideoEnd?.call();
        }
      });

      _isInitialized = true;
      await _loadVideo();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('初始化播放器失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadVideo() async {
    if (!_isInitialized) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _playerService.playVideo(widget.videoUrl);
      _isPlaying = true;
      
      // 获取音轨信息
      _audioTracks = await _playerService.getAudioTracks();
      _currentAudioTrackIndex = await _playerService.getCurrentAudioTrackIndex();
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载视频失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _togglePlayPause() async {
    if (!_isInitialized) return;

    await _playerService.togglePlayPause();
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  Future<void> _switchAudioTrack(int index) async {
    if (!_isInitialized || index < 0 || index >= _audioTracks.length) return;

    await _playerService.setAudioTrack(index);
    setState(() {
      _currentAudioTrackIndex = index;
      _showAudioTracks = false;
    });
  }

  @override
  void dispose() {
    // 注意：不要在这里释放播放器资源，因为可能被其他组件共享
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoController = _playerService.getVideoController();

    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 视频播放区域
          if (_isInitialized && videoController != null)
            Video(
              controller: videoController,
              width: widget.width,
              height: widget.height,
              controls: null, // 不显示控制条
            ),
          
          // 加载指示器
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),
          
          // 播放/暂停按钮
          if (!_isLoading)
            Positioned(
              bottom: 16,
              left: 16,
              child: FloatingActionButton(
                onPressed: _togglePlayPause,
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
                mini: true,
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                ),
              ),
            ),
          
          // 音轨切换按钮
          if (!_isLoading && _audioTracks.length > 1)
            Positioned(
              bottom: 16,
              right: 16,
              child: Column(
                children: [
                  FloatingActionButton(
                    onPressed: () {
                      setState(() {
                        _showAudioTracks = !_showAudioTracks;
                      });
                    },
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                    mini: true,
                    child: const Icon(Icons.audiotrack),
                  ),
                  
                  // 音轨选择下拉菜单
                  if (_showAudioTracks)
                    Positioned(
                      bottom: 56,
                      right: 0,
                      child: Container(
                        width: 200,
                        constraints: const BoxConstraints(maxHeight: 300),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _audioTracks.length,
                          itemBuilder: (context, index) {
                            final track = _audioTracks[index];
                            return ListTile(
                              title: Text(
                                track.title ?? '音轨 $index',
                                style: TextStyle(
                                  color: _currentAudioTrackIndex == index
                                      ? Colors.blue
                                      : Colors.white,
                                ),
                              ),
                              subtitle: Text(
                                '${track.language ?? '未知'} - ${track.codec ?? '未知编码'}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              onTap: () => _switchAudioTrack(index),
                              trailing: _currentAudioTrackIndex == index
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.blue,
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// 自定义控制器（无控制UI）
class NoVideoControls extends StatelessWidget {
  const NoVideoControls({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}