/// HDMI投屏服务
/// 用于管理HDMI投屏功能，支持将视频内容投放到外部显示器
/// 采用单例模式设计，确保全局只有一个实例管理投屏状态

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l_ktv/models/song.dart';

/// HDMI投屏服务类
/// 负责与原生平台通信，管理投屏状态和操作
class HDMICastService {
  // 单例模式实现
  static final HDMICastService _instance = HDMICastService._privateConstructor();
  factory HDMICastService() => _instance;
  HDMICastService._privateConstructor();

  /// 与原生平台通信的MethodChannel
  /// 用于调用原生方法实现投屏功能
  static const MethodChannel _channel = MethodChannel('hdmi_cast');
  
  /// 当前投屏状态
  bool _isCasting = false;
  
  /// 外部显示器是否可用
  bool _isExternalDisplayAvailable = false;
  
  /// 当前正在投屏的歌曲
  Song? _currentCastingSong;
  
  /// 投屏状态监听器列表
  /// 用于通知UI层投屏状态变化
  final List<Function(bool)> _castingStatusListeners = [];
  
  /// 当前歌曲监听器列表
  /// 用于通知UI层当前投屏歌曲变化
  final List<Function(Song?)> _currentSongListeners = [];

  /// 初始化HDMI投屏服务
  /// 检查外部显示器状态并设置监听器
  /// 
  /// @return Future<void> 初始化完成的Future
  Future<void> initialize() async {
    try {
      // 检查是否有外部显示器可用
      _isExternalDisplayAvailable = await _channel.invokeMethod('isExternalDisplayAvailable') ?? false;
      print('外部显示器状态: $_isExternalDisplayAvailable');
      
      // 监听外部显示器连接状态变化
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onExternalDisplayChanged') {
          final bool available = call.arguments['available'] ?? false;
          _isExternalDisplayAvailable = available;
          print('外部显示器状态变化: $available');
        }
      });
    } catch (e) {
      print('初始化HDMI投屏服务失败: $e');
      _isExternalDisplayAvailable = false;
    }
  }

  /// 开始投屏
  /// 将指定歌曲投放到外部显示器
  /// 
  /// @param song 要投屏的歌曲对象
  /// @param context Flutter上下文
  /// @return Future<bool> 投屏是否成功
  Future<bool> startCasting(Song song, BuildContext context) async {
    // 检查是否有外部显示器可用
    if (!_isExternalDisplayAvailable) {
      print('没有外部显示器可用');
      return false;
    }

    try {
      // 调用原生方法开始投屏
      final success = await _channel.invokeMethod('startCasting', {
        'videoUrl': song.videoUrl,      // 视频URL
        'title': song.title,            // 歌曲标题
        'artist': song.artist,          // 歌手名称
      });
      
      if (success) {
        // 更新内部状态
        _isCasting = true;
        _currentCastingSong = song;
        // 通知所有监听器
        _notifyCastingStatusListeners();
        _notifyCurrentSongListeners();
        print('开始投屏: ${song.title}');
      }
      
      return success;
    } catch (e) {
      print('开始投屏失败: $e');
      return false;
    }
  }

  /// 停止投屏
  /// 关闭当前的投屏会话
  /// 
  /// @return Future<bool> 停止投屏是否成功
  Future<bool> stopCasting() async {
    // 如果当前没有投屏，直接返回成功
    if (!_isCasting) {
      return true;
    }

    try {
      // 调用原生方法停止投屏
      final success = await _channel.invokeMethod('stopCasting');
      
      if (success) {
        // 更新内部状态
        _isCasting = false;
        _currentCastingSong = null;
        // 通知所有监听器
        _notifyCastingStatusListeners();
        _notifyCurrentSongListeners();
        print('停止投屏');
      }
      
      return success;
    } catch (e) {
      print('停止投屏失败: $e');
      return false;
    }
  }

  /// 切换投屏状态
  /// 如果当前正在投屏则停止，否则开始投屏
  /// 
  /// @param song 要投屏的歌曲对象
  /// @param context Flutter上下文
  /// @return Future<bool> 操作是否成功
  Future<bool> toggleCasting(Song song, BuildContext context) async {
    if (_isCasting) {
      return await stopCasting();
    } else {
      return await startCasting(song, context);
    }
  }

  /// 更新当前投屏的歌曲
  /// 在不中断投屏会话的情况下切换到新歌曲
  /// 
  /// @param song 新的歌曲对象
  /// @return Future<bool> 更新是否成功
  Future<bool> updateCastingSong(Song song) async {
    // 如果当前没有投屏，则直接开始投屏
    if (!_isCasting) {
      return await startCasting(song, null as BuildContext);
    }

    try {
      // 调用原生方法更新投屏内容
      final success = await _channel.invokeMethod('updateCastingSong', {
        'videoUrl': song.videoUrl,      // 新视频URL
        'title': song.title,            // 新歌曲标题
        'artist': song.artist,          // 新歌手名称
      });
      
      if (success) {
        // 更新内部状态
        _currentCastingSong = song;
        // 通知所有监听器
        _notifyCurrentSongListeners();
        print('更新投屏歌曲: ${song.title}');
      }
      
      return success;
    } catch (e) {
      print('更新投屏歌曲失败: $e');
      return false;
    }
  }

  /// 暂停投屏视频
  /// 暂停当前正在播放的投屏内容
  /// 
  /// @return Future<bool> 暂停是否成功
  Future<bool> pauseCasting() async {
    // 如果当前没有投屏，返回失败
    if (!_isCasting) {
      return false;
    }

    try {
      // 调用原生方法暂停投屏
      return await _channel.invokeMethod('pauseCasting');
    } catch (e) {
      print('暂停投屏失败: $e');
      return false;
    }
  }

  /// 恢复投屏视频
  /// 恢复之前暂停的投屏内容
  /// 
  /// @return Future<bool> 恢复是否成功
  Future<bool> resumeCasting() async {
    // 如果当前没有投屏，返回失败
    if (!_isCasting) {
      return false;
    }

    try {
      // 调用原生方法恢复投屏
      return await _channel.invokeMethod('resumeCasting');
    } catch (e) {
      print('恢复投屏失败: $e');
      return false;
    }
  }

  /// 获取当前投屏状态
  /// 
  /// @return bool 是否正在投屏
  bool isCasting() {
    return _isCasting;
  }

  /// 获取外部显示器是否可用
  /// 
  /// @return bool 外部显示器是否可用
  bool isExternalDisplayAvailable() {
    return _isExternalDisplayAvailable;
  }

  /// 获取当前投屏的歌曲
  /// 
  /// @return Song? 当前投屏的歌曲，如果没有则返回null
  Song? getCurrentCastingSong() {
    return _currentCastingSong;
  }

  /// 添加投屏状态监听器
  /// 当投屏状态变化时会调用监听器
  /// 
  /// @param listener 状态变化监听器函数
  void addCastingStatusListener(Function(bool) listener) {
    _castingStatusListeners.add(listener);
    // 立即通知当前状态
    listener(_isCasting);
  }

  /// 移除投屏状态监听器
  /// 
  /// @param listener 要移除的监听器函数
  void removeCastingStatusListener(Function(bool) listener) {
    _castingStatusListeners.remove(listener);
  }

  /// 添加当前歌曲监听器
  /// 当投屏歌曲变化时会调用监听器
  /// 
  /// @param listener 歌曲变化监听器函数
  void addCurrentSongListener(Function(Song?) listener) {
    _currentSongListeners.add(listener);
    // 立即通知当前歌曲
    listener(_currentCastingSong);
  }

  /// 移除当前歌曲监听器
  /// 
  /// @param listener 要移除的监听器函数
  void removeCurrentSongListener(Function(Song?) listener) {
    _currentSongListeners.remove(listener);
  }

  /// 通知所有投屏状态监听器
  /// 内部方法，用于广播投屏状态变化
  void _notifyCastingStatusListeners() {
    for (final listener in _castingStatusListeners) {
      try {
        listener(_isCasting);
      } catch (e) {
        print('通知投屏状态监听器失败: $e');
      }
    }
  }

  /// 通知所有当前歌曲监听器
  /// 内部方法，用于广播当前投屏歌曲变化
  void _notifyCurrentSongListeners() {
    for (final listener in _currentSongListeners) {
      try {
        listener(_currentCastingSong);
      } catch (e) {
        print('通知当前歌曲监听器失败: $e');
      }
    }
  }

  /// 获取外部显示器信息
  /// 返回外部显示器的详细信息，如分辨率、刷新率等
  /// 
  /// @return Future<Map<String, dynamic>?> 显示器信息映射，如果获取失败则返回null
  Future<Map<String, dynamic>?> getExternalDisplayInfo() async {
    try {
      return await _channel.invokeMethod('getExternalDisplayInfo');
    } catch (e) {
      print('获取外部显示器信息失败: $e');
      return null;
    }
  }

  /// 设置投屏模式
  /// 切换不同的投屏显示模式
  /// 
  /// @param mode 要设置的投屏模式
  /// @return Future<bool> 设置是否成功
  Future<bool> setCastingMode(CastingMode mode) async {
    try {
      return await _channel.invokeMethod('setCastingMode', {
        'mode': mode.index,  // 模式索引值
      });
    } catch (e) {
      print('设置投屏模式失败: $e');
      return false;
    }
  }

  /// 获取当前投屏模式
  /// 
  /// @return Future<CastingMode> 当前的投屏模式
  Future<CastingMode> getCastingMode() async {
    try {
      final int modeIndex = await _channel.invokeMethod('getCastingMode') ?? 0;
      return CastingMode.values[modeIndex];
    } catch (e) {
      print('获取投屏模式失败: $e');
      return CastingMode.videoOnly;  // 默认返回仅视频模式
    }
  }
}

/// 投屏模式枚举
/// 定义了应用支持的不同投屏显示模式
enum CastingMode {
  videoOnly,      // 仅视频 - 只在外部显示器上显示视频内容
  mirrorAll,      // 镜像所有内容 - 将主屏幕内容完全镜像到外部显示器
  customLayout    // 自定义布局 - 使用自定义布局在外部显示器上显示内容
}