/// HDMI投屏按钮组件
/// 用于控制HDMI投屏功能
/// 提供直观的投屏状态指示和操作入口

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:l_ktv/providers/cast_provider.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/services/hdmi_cast_service.dart' show CastingMode;

/// HDMI投屏按钮组件
/// 显示当前投屏状态并提供投屏控制功能
class HDMICastButton extends StatelessWidget {
  /// 当前播放的歌曲
  /// 如果为null，则无法开始投屏
  final Song? currentSong;
  
  /// 按钮图标大小
  final double size;
  
  /// 按钮图标颜色
  /// 仅在未投屏状态下生效
  final Color color;

  /// 构造函数
  /// 
  /// @param key Widget唯一标识
  /// @param currentSong 当前播放的歌曲，可选
  /// @param size 按钮图标大小，默认为24.0
  /// @param color 按钮图标颜色，默认为白色
  const HDMICastButton({
    super.key,
    this.currentSong,
    this.size = 24.0,
    this.color = Colors.white,
  });

  /// 构建UI组件
  /// 
  /// @param context BuildContext上下文
  /// @return Widget 构建完成的UI组件
  @override
  Widget build(BuildContext context) {
    // 使用Consumer监听CastProvider状态变化
    return Consumer<CastProvider>(
      builder: (context, castProvider, child) {
        return IconButton(
          // 根据投屏状态显示不同图标
          icon: Icon(
            castProvider.isCasting
                ? Icons.tv                    // 正在投屏
                : castProvider.isExternalDisplayAvailable
                    ? Icons.tv_outlined       // 未投屏但有外部显示器
                    : Icons.tv_off_outlined,  // 无外部显示器
            size: size,
            // 根据投屏状态显示不同颜色
            color: castProvider.isCasting
                ? Colors.blue                 // 正在投屏时显示蓝色
                : castProvider.isExternalDisplayAvailable
                    ? color                   // 未投屏但有外部显示器时显示自定义颜色
                    : Colors.grey,            // 无外部显示器时显示灰色
          ),
          // 点击事件处理
          onPressed: () {
            _handleCastButtonPressed(context, castProvider);
          },
          // 根据状态显示不同提示文本
          tooltip: castProvider.isCasting
              ? '停止投屏'
              : castProvider.isExternalDisplayAvailable
                  ? '开始投屏'
                  : '无外部显示器',
        );
      },
    );
  }

  /// 处理投屏按钮点击事件
  /// 
  /// @param context BuildContext上下文
  /// @param castProvider CastProvider实例
  void _handleCastButtonPressed(BuildContext context, CastProvider castProvider) {
    // 检查外部显示器是否可用
    if (!castProvider.isExternalDisplayAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('未检测到外部显示器')),
      );
      return;
    }

    // 检查是否有可投屏的歌曲
    if (currentSong == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有可投屏的歌曲')),
      );
      return;
    }

    // 根据当前状态执行相应操作
    if (castProvider.isCasting) {
      // 当前正在投屏，停止投屏
      castProvider.stopCasting();
    } else {
      // 当前未投屏，开始投屏
      castProvider.startCasting(currentSong!, context);
    }
  }
}

/// 投屏设置对话框
/// 提供投屏相关的设置选项
class CastSettingsDialog extends StatelessWidget {
  /// 构造函数
  /// 
  /// @param key Widget唯一标识
  const CastSettingsDialog({super.key});

  /// 构建UI组件
  /// 
  /// @param context BuildContext上下文
  /// @return Widget 构建完成的UI组件
  @override
  Widget build(BuildContext context) {
    // 使用Consumer监听CastProvider状态变化
    return Consumer<CastProvider>(
      builder: (context, castProvider, child) {
        return AlertDialog(
          title: const Text('投屏设置'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 显示外部显示器状态
              Text(
                '外部显示器状态: ${castProvider.isExternalDisplayAvailable ? '已连接' : '未连接'}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              
              // 投屏模式选择
              const Text('投屏模式:', style: TextStyle(fontSize: 16)),
              
              // 仅视频模式选项
              RadioListTile<CastingMode>(
                title: const Text('仅视频'),
                value: CastingMode.videoOnly,
                groupValue: castProvider.castingMode,
                onChanged: (mode) {
                  if (mode != null) {
                    castProvider.setCastingMode(mode);
                  }
                },
              ),
              
              // 镜像所有内容模式选项
              RadioListTile<CastingMode>(
                title: const Text('镜像所有内容'),
                value: CastingMode.mirrorAll,
                groupValue: castProvider.castingMode,
                onChanged: (mode) {
                  if (mode != null) {
                    castProvider.setCastingMode(mode);
                  }
                },
              ),
              
              // 自定义布局模式选项
              RadioListTile<CastingMode>(
                title: const Text('自定义布局'),
                value: CastingMode.customLayout,
                groupValue: castProvider.castingMode,
                onChanged: (mode) {
                  if (mode != null) {
                    castProvider.setCastingMode(mode);
                  }
                },
              ),
            ],
          ),
          actions: [
            // 关闭按钮
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }
}