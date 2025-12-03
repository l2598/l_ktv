import 'package:flutter/foundation.dart';
import 'cast_service.dart';
import 'cast_device.dart';
import 'cast_state.dart';

class CastManager {
  static final CastManager _instance = CastManager._internal();
  late CastService _castService;
  final CastState _castState = CastState();

  factory CastManager() {
    return _instance;
  }

  CastManager._internal() {
    _castService = CastService(_castState);
  }

  // 初始化投屏服务
  Future<void> initialize() async {
    await _castService.initialize();
  }

  // 搜索可用投屏设备
  Future<void> searchDevices() async {
    await _castService.searchDevices();
  }

  // 连接到指定设备
  Future<void> connectToDevice(CastDevice device) async {
    await _castService.connectToDevice(device);
  }

  // 断开当前连接
  Future<void> disconnect() async {
    await _castService.disconnect();
  }

  // 开始投屏
  Future<void> startCasting(String mediaUrl, String title) async {
    await _castService.startCasting(mediaUrl, title);
  }

  // 暂停投屏
  Future<void> pauseCasting() async {
    await _castService.pauseCasting();
  }

  // 继续投屏
  Future<void> resumeCasting() async {
    await _castService.resumeCasting();
  }

  // 获取当前投屏状态
  ValueNotifier<CastStatus> get castStatus => _castState.castStatus;

  // 获取可用设备列表
  ValueNotifier<List<CastDevice>> get availableDevices => _castState.availableDevices;

  // 获取当前连接的设备
  CastDevice? get currentDevice => _castState.currentDevice;

  // 获取错误信息
  ValueNotifier<String?> get errorMessage => _castState.errorMessage;

  // 释放资源
  void dispose() {
    _castService.dispose();
  }
}
