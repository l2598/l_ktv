/// 投屏状态管理
/// 用于管理应用中的HDMI投屏状态
/// 继承自ChangeNotifier，提供状态管理和通知功能

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:l_ktv/models/song.dart';
import 'package:l_ktv/core/services/hdmi_cast_service.dart';

/// 投屏状态提供者
/// 负责管理应用中的投屏相关状态，并向UI层提供状态更新通知
class CastProvider extends ChangeNotifier {
  /// HDMI投屏服务实例
  /// 使用单例模式获取HDMICastService实例
  final HDMICastService _castService = HDMICastService();
  
  /// 当前投屏状态
  bool _isCasting = false;
  
  /// 是否正在连接中
  bool _isConnecting = false;
  
  /// 外部显示器是否可用
  bool _isExternalDisplayAvailable = false;
  
  /// 当前正在投屏的歌曲
  Song? _currentCastingSong;
  
  /// 当前投屏模式
  CastingMode _castingMode = CastingMode.videoOnly;

  /// 状态获取方法 - 是否正在投屏
  bool get isCasting => _isCasting;
  
  /// 状态获取方法 - 是否正在连接中
  bool get isConnecting => _isConnecting;
  
  /// 状态获取方法 - 外部显示器是否可用
  bool get isExternalDisplayAvailable => _isExternalDisplayAvailable;
  
  /// 状态获取方法 - 当前投屏歌曲
  Song? get currentCastingSong => _currentCastingSong;
  
  /// 状态获取方法 - 当前投屏模式
  CastingMode get castingMode => _castingMode;

  /// 初始化投屏服务
  /// 初始化HDMICastService并同步初始状态
  /// 
  /// @return Future<void> 初始化完成的Future
  Future<void> initialize() async {
    try {
      // 初始化底层投屏服务
      await _castService.initialize();
      
      // 获取初始状态
      _isExternalDisplayAvailable = _castService.isExternalDisplayAvailable();
      _isCasting = _castService.isCasting();
      _currentCastingSong = _castService.getCurrentCastingSong();
      
      // 设置监听器，监听底层服务状态变化
      _setupListeners();
      
      // 通知UI层状态已更新
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('初始化投屏服务失败: $e');
      }
    }
  }

  /// 开始投屏
  /// 将指定歌曲投放到外部显示器
  /// 
  /// @param song 要投屏的歌曲对象
  /// @param context Flutter上下文
  /// @return Future<bool> 投屏是否成功
  Future<bool> startCasting(Song song, BuildContext context) async {
    try {
      // 调用底层服务开始投屏
      final success = await _castService.startCasting(song, context);
      
      if (success) {
        // 更新本地状态
        _isCasting = true;
        _currentCastingSong = song;
        // 通知UI层状态已更新
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('开始投屏失败: $e');
      }
      return false;
    }
  }

  /// 停止投屏
  /// 关闭当前的投屏会话
  /// 
  /// @return Future<bool> 停止投屏是否成功
  Future<bool> stopCasting() async {
    try {
      // 调用底层服务停止投屏
      final success = await _castService.stopCasting();
      
      if (success) {
        // 更新本地状态
        _isCasting = false;
        _currentCastingSong = null;
        // 通知UI层状态已更新
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('停止投屏失败: $e');
      }
      return false;
    }
  }

  /// 断开投屏连接
  /// 与stopCasting功能相同，为了API兼容性
  Future<void> disconnect() async {
    await stopCasting();
  }

  /// 显示投屏设备列表
  /// 显示可用的投屏设备列表供用户选择
  /// 
  /// @param context Flutter上下文
  Future<void> showCastDevices(BuildContext context) async {
    try {
      _isConnecting = true;
      notifyListeners();

      // 模拟获取设备列表
      await Future.delayed(const Duration());
      
      // 显示设备选择对话框
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('选择投屏设备'),
          content: const Text('当前只有外部显示器可用'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('连接'),
            ),
          ],
        ),
      );

      if (result == true && _currentCastingSong != null) {
        await startCasting(_currentCastingSong!, context);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('显示投屏设备列表失败: $e');
      }
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  /// 切换投屏状态
  /// 如果当前正在投屏则停止，否则开始投屏
  /// 
  /// @param song 要投屏的歌曲对象
  /// @param context Flutter上下文
  /// @return Future<bool> 操作是否成功
  Future<bool> toggleCasting(Song song, BuildContext context) async {
    try {
      // 调用底层服务切换投屏状态
      final success = await _castService.toggleCasting(song, context);
      
      if (success) {
        // 更新本地状态
        _isCasting = !_isCasting;
        _currentCastingSong = _isCasting ? song : null;
        // 通知UI层状态已更新
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('切换投屏状态失败: $e');
      }
      return false;
    }
  }

  /// 更新当前投屏的歌曲
  /// 在不中断投屏会话的情况下切换到新歌曲
  /// 
  /// @param song 新的歌曲对象
  /// @return Future<bool> 更新是否成功
  Future<bool> updateCastingSong(Song song) async {
    try {
      // 调用底层服务更新投屏歌曲
      final success = await _castService.updateCastingSong(song);
      
      if (success) {
        // 更新本地状态
        _currentCastingSong = song;
        // 通知UI层状态已更新
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('更新投屏歌曲失败: $e');
      }
      return false;
    }
  }

  /// 暂停投屏视频
  /// 暂停当前正在播放的投屏内容
  /// 
  /// @return Future<bool> 暂停是否成功
  Future<bool> pauseCasting() async {
    try {
      // 调用底层服务暂停投屏
      return await _castService.pauseCasting();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('暂停投屏失败: $e');
      }
      return false;
    }
  }

  /// 恢复投屏视频
  /// 恢复之前暂停的投屏内容
  /// 
  /// @return Future<bool> 恢复是否成功
  Future<bool> resumeCasting() async {
    try {
      // 调用底层服务恢复投屏
      return await _castService.resumeCasting();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('恢复投屏失败: $e');
      }
      return false;
    }
  }

  /// 设置投屏模式
  /// 切换不同的投屏显示模式
  /// 
  /// @param mode 要设置的投屏模式
  /// @return Future<bool> 设置是否成功
  Future<bool> setCastingMode(CastingMode mode) async {
    try {
      // 调用底层服务设置投屏模式
      final success = await _castService.setCastingMode(mode);
      
      if (success) {
        // 更新本地状态
        _castingMode = mode;
        // 通知UI层状态已更新
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('设置投屏模式失败: $e');
      }
      return false;
    }
  }

  /// 获取外部显示器信息
  /// 返回外部显示器的详细信息，如分辨率、刷新率等
  /// 
  /// @return Future<Map<String, dynamic>?> 显示器信息映射，如果获取失败则返回null
  Future<Map<String, dynamic>?> getExternalDisplayInfo() async {
    try {
      // 调用底层服务获取显示器信息
      return await _castService.getExternalDisplayInfo();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('获取外部显示器信息失败: $e');
      }
      return null;
    }
  }

  /// 设置监听器
  /// 内部方法，用于监听底层服务的状态变化
  void _setupListeners() {
    // 监听投屏状态变化
    _castService.addCastingStatusListener((isCasting) {
      _isCasting = isCasting;
      notifyListeners();
    });
    
    // 监听当前投屏歌曲变化
    _castService.addCurrentSongListener((song) {
      _currentCastingSong = song;
      notifyListeners();
    });
  }
}