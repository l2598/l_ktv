import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:l_ktv/components/common/audio_wave.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/widgets/song_list_dialog.dart';
import 'package:l_ktv/widgets/video_player_widget.dart';
import 'package:l_ktv/widgets/cast_button.dart';
import 'package:l_ktv/providers/media_provider.dart';
import 'dart:async';

class PlayerBar extends StatefulWidget {
  final Song currentSong;
  final bool isPlaying;
  final Function() onPlayPause;
  final Function() onPrevious;
  final Function() onNext;

  const PlayerBar({
    Key? key,
    required this.currentSong,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
  }) : super(key: key);

  @override
  State<PlayerBar> createState() => _PlayerBarState();
}

class _PlayerBarState extends State<PlayerBar> {
  List<Song> songList = [];
  bool _isVideoPlaying = false;
  bool _showAudioTracks = false;

  @override
  void initState() {
    super.initState();
    // Initialize with current song and some mock songs
    songList = [
      widget.currentSong,
      Song(
        id: '2',
        title: '七里香',
        artist: '周杰伦',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://example.com/audio/2.mp3',
        videoUrl: 'https://example.com/video/2.mp4',
        duration: const Duration(minutes: 4, seconds: 59),
      ),
      Song(
        id: '3',
        title: '青花瓷',
        artist: '周杰伦',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://example.com/audio/3.mp3',
        videoUrl: 'https://example.com/video/3.mp4',
        duration: const Duration(minutes: 3, seconds: 59),
      ),
      Song(
        id: '4',
        title: '稻香',
        artist: '周杰伦',
        albumCover: 'https://p26-doubao-search-sign.byteimg.com/labis/ffb8b0669f9bd577726898c2a5550b38~tplv-be4g95zd3a-image.jpeg?rk3s=542c0f93&x-expires=1779161808&x-signature=3ASh8IwTq9H2TUjoxGHrQAfdRsA%3D',
        audioUrl: 'https://example.com/audio/4.mp3',
        videoUrl: 'https://example.com/video/4.mp4',
        duration: const Duration(minutes: 4, seconds: 32),
      ),
    ];

    // 初始化媒体播放器
    _initializeMediaPlayer();
  }

  @override
  void didUpdateWidget(covariant PlayerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当播放状态改变时更新视频播放状态
    if (oldWidget.isPlaying != widget.isPlaying) {
      _isVideoPlaying = widget.isPlaying;
      _updateVideoPlaybackState();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initializeMediaPlayer() async {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    await mediaProvider.initializePlayer();
    
    // 如果有视频URL，开始播放视频
    if (widget.currentSong.videoUrl != null && widget.currentSong.videoUrl!.isNotEmpty) {
      await mediaProvider.playVideo(widget.currentSong.videoUrl!);
      _isVideoPlaying = true;
    }
  }

  Future<void> _updateVideoPlaybackState() async {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    if (_isVideoPlaying) {
      await mediaProvider.play();
    } else {
      await mediaProvider.pause();
    }
  }


  void _toggleAudioTracks() {
    setState(() {
      _showAudioTracks = !_showAudioTracks;
    });
  }

  Future<void> _switchAudioTrack(int index) async {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    await mediaProvider.switchAudioTrack(index);
    setState(() {
      _showAudioTracks = false;
    });
  }

  void _handleSongTop(Song song) {
    setState(() {
      final index = songList.indexOf(song);
      if (index != -1) {
        songList[index] = song.copyWith(isTop: !song.isTop);
      }
    });
  }

  void _handleSongFavorite(Song song) {
    setState(() {
      final index = songList.indexOf(song);
      if (index != -1) {
        songList[index] = song.copyWith(isFavorite: !song.isFavorite);
      }
    });
  }

  void _handleSongRemoved(Song song) {
    setState(() {
      songList.remove(song);
    });
  }

  void _handleSongSelected(Song song) {
    // In a real app, this would change the current playing song
    // For now, just close the dialog
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Video player and song info
          Row(
            children: [
              // Video player container
              Container(
                width: 85, // 增加宽度以更好地显示视频
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: const Color(0xFF333333),
                    width: 1,
                  ),
                ),
                child: widget.currentSong.videoUrl != null && widget.currentSong.videoUrl!.isNotEmpty
                    ? VideoPlayerWidget(
                        videoUrl: widget.currentSong.videoUrl!,
                        width: 85,
                        height: 48,
                        autoPlay: _isVideoPlaying,
                        onVideoEnd: () {
                          // 视频播放结束时的处理
                          widget.onNext();
                        },
                      )
                    : Stack(
                        children: [
                          // 视频背景（使用专辑封面作为占位符）
                          Positioned.fill(
                            child: Image.network(
                              widget.currentSong.albumCover,
                              fit: BoxFit.cover,
                              color: Colors.black54,
                              colorBlendMode: BlendMode.darken,
                            ),
                          ),
                          Positioned.fill(
                            child: Container(
                              color: Colors.black38,
                              child: const Center(
                                child: Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              
              const SizedBox(width: 12),
              
              // Song info
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.currentSong.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.currentSong.artist,
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const Spacer(),
          
          // Playback controls
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                color: const Color(0xFF999999),
                onPressed: widget.onPrevious,
              ),
              IconButton(
                icon: const Icon(Icons.fast_rewind),
                color: const Color(0xFF999999),
                onPressed: () {},
              ),
              MetalButton(
                onPressed: widget.onPlayPause,
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    widget.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.fast_forward),
                color: const Color(0xFF999999),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                color: const Color(0xFF999999),
                onPressed: widget.onNext,
              ),
            ],
          ),
          
          const Spacer(),
          
          // Audio wave, audio tracks, playlist and cast
          Row(
            children: [
              const AudioWaveAnimation(isPlaying: true),
              const SizedBox(width: 12),
              // 音轨切换按钮
              Consumer<MediaProvider>(
                builder: (context, mediaProvider, child) {
                  return IconButton(
                    icon: const Icon(Icons.audiotrack),
                    color: const Color(0xFF999999),
                    onPressed: _toggleAudioTracks,
                  );
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.list),
                color: const Color(0xFF999999),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => SongListDialog(
                      currentSongId: widget.currentSong.id,
                      songs: songList,
                      onSongSelected: _handleSongSelected,
                      onSongRemoved: _handleSongRemoved,
                      onSongTop: _handleSongTop,
                      onSongFavorite: _handleSongFavorite,
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              const CastButton(),
            ],
          ),
          
          // 音轨选择下拉菜单
          if (_showAudioTracks)
            Positioned(
              bottom: 60,
              right: 80,
              child: Consumer<MediaProvider>(
                builder: (context, mediaProvider, child) {
                  return Container(
                    width: 200,
                    // maxHeight: 300,
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: mediaProvider.audioTracks.length,
                      itemBuilder: (context, index) {
                        final track = mediaProvider.audioTracks[index];
                        return ListTile(
                          title: Text(
                            track.title ?? '音轨 $index',
                            style: TextStyle(
                              color: mediaProvider.currentAudioTrackIndex == index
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
                          trailing: mediaProvider.currentAudioTrackIndex == index
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.blue,
                                )
                              : null,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
