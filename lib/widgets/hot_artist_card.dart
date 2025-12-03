/// 热门歌手卡片组件
/// 用于显示热门歌手的头像和名称

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l_ktv/models/artist.dart';

/// 热门歌手卡片组件
class HotArtistCard extends ConsumerWidget {
  /// 歌手数据
  final Artist artist;
  
  /// 点击回调
  final VoidCallback? onTap;
  
  /// 构造函数
  /// 
  /// @param artist 歌手数据
  /// @param onTap 点击回调
  const HotArtistCard({
    super.key,
    required this.artist,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          // 歌手头像
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: artist.avatarUrl != null && artist.avatarUrl!.isNotEmpty
                ? Image.network(
                    artist.avatarUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultAvatar();
                    },
                  )
                : _buildDefaultAvatar(),
          ),
          
          const SizedBox(height: 8),
          
          // 歌手名称
          SizedBox(
            width: 80,
            child: Text(
              artist.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
  
  /// 构建默认头像
  Widget _buildDefaultAvatar() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(50),
      ),
      alignment: Alignment.center,
      child: Text(
        artist.firstLetter ?? '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}