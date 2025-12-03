/// 投屏按钮组件
/// 用于控制视频投屏功能

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/providers/cast_provider.dart';

/// 投屏按钮组件
class CastButton extends StatelessWidget {
  /// 按钮大小
  final double size;

  /// 按钮颜色
  final Color color;

  /// 构造函数
  const CastButton({
    super.key,
    this.size = 24.0,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final castProvider = Provider.of<CastProvider>(context);
    final isCasting = castProvider.isCasting;

    return IconButton(
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            isCasting ? Icons.cast_connected : Icons.cast,
            size: size,
            color: color,
          ),

        ],
      ),
      onPressed: () {
        if (isCasting) {
          castProvider.stopCasting();
        } else {
          // 显示提示，因为CastProvider没有提供显示设备列表的方法
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('请在播放界面选择歌曲进行投屏')),
          );
        }
      },
      tooltip: isCasting ? '断开投屏' : '连接投屏',
    );
  }
}