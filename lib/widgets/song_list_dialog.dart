import 'package:flutter/material.dart';
import 'package:l_ktv/app/theme.dart';
import 'package:l_ktv/components/common/metal_button.dart';
import 'package:l_ktv/models/song.dart';

class SongListDialog extends StatefulWidget {
  final String currentSongId;
  final List<Song> songs;
  final Function(Song) onSongSelected;
  final Function(Song) onSongRemoved;
  final Function(Song) onSongTop;
  final Function(Song) onSongFavorite;

  const SongListDialog({
    Key? key,
    required this.currentSongId,
    required this.songs,
    required this.onSongSelected,
    required this.onSongRemoved,
    required this.onSongTop,
    required this.onSongFavorite,
  }) : super(key: key);

  @override
  State<SongListDialog> createState() => _SongListDialogState();
}

class _SongListDialogState extends State<SongListDialog> {
  List<Song> _sortedSongs = [];

  @override
  void initState() {
    super.initState();
    _sortSongs();
  }

  @override
  void didUpdateWidget(covariant SongListDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.songs != widget.songs) {
      _sortSongs();
    }
  }

  void _sortSongs() {
    // 先按置顶状态排序，然后按添加顺序排序
    _sortedSongs = List.from(widget.songs)
      ..sort((a, b) {
        if (a.isTop && !b.isTop) return -1;
        if (!a.isTop && b.isTop) return 1;
        return widget.songs.indexOf(a) - widget.songs.indexOf(b);
      });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.darkColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        // maxWidth: 400,
        // maxHeight: MediaQuery.of(context).size.height * 0.7,
        decoration: AppTheme.glassEffect,
        child: Column(
          children: [
            // Dialog header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFF333333),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '已点歌曲列表',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  MetalButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        Icons.close,
                        color: Color(0xFF999999),
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Song list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _sortedSongs.length,
                itemBuilder: (context, index) {
                  final song = _sortedSongs[index];
                  final isCurrent = song.id == widget.currentSongId;
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isCurrent ? Colors.white10 : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (song.isTop)
                            const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.push_pin,
                                color: Color(0xFF999999),
                                size: 16,
                              ),
                            ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              song.albumCover,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              color: Colors.black54,
                              colorBlendMode: BlendMode.darken,
                            ),
                          ),
                        ],
                      ),
                      title: Text(
                        song.title,
                        style: TextStyle(
                          color: isCurrent ? Colors.white : const Color(0xFFCCCCCC),
                          fontSize: 14,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        song.artist,
                        style: TextStyle(
                          color: isCurrent ? const Color(0xFFCCCCCC) : const Color(0xFF999999),
                          fontSize: 12,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatDuration(song.duration),
                            style: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              song.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: song.isFavorite ? Colors.red : const Color(0xFF999999),
                              size: 16,
                            ),
                            onPressed: () => widget.onSongFavorite(song),
                          ),
                          IconButton(
                            icon: Icon(
                              song.isTop ? Icons.push_pin : Icons.push_pin_outlined,
                              color: song.isTop ? Colors.white : const Color(0xFF999999),
                              size: 16,
                            ),
                            onPressed: () => widget.onSongTop(song),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF999999),
                              size: 16,
                            ),
                            onPressed: () => widget.onSongRemoved(song),
                          ),
                        ],
                      ),
                      onTap: () => widget.onSongSelected(song),
                    ),
                  );
                },
              ),
            ),
            
            // Dialog footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Color(0xFF333333),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '共 ${widget.songs.length} 首歌曲',
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 14,
                    ),
                  ),
                  Row(
                    children: [
                      MetalButton(
                        onPressed: () {
                          // Implement clear all
                          if (widget.songs.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: AppTheme.darkColor,
                                title: const Text(
                                  '清空列表',
                                  style: TextStyle(color: Colors.white),
                                ),
                                content: const Text(
                                  '确定要清空已点歌曲列表吗？',
                                  style: TextStyle(color: Color(0xFFCCCCCC)),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('取消'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      // Implement clear all logic
                                      Navigator.pop(context);
                                      Navigator.pop(context);
                                    },
                                    child: const Text('确定'),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                        child: const Text(
                          '清空列表',
                          style: TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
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
