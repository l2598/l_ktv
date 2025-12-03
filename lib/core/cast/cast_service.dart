import 'dart:async' show StreamSubscription, Timer, Future, Duration;
import 'package:flutter/foundation.dart' show debugPrint, defaultTargetPlatform, TargetPlatform;
import 'cast_device.dart';
import 'cast_state.dart';

// 模拟投屏服务实现
class CastService {
  final CastState _castState;
  StreamSubscription? _simulatedDeviceStream;
  Timer? _simulatedSearchTimer;

  CastService(this._castState);

  Future<void> initialize() async {
    // 模拟初始化
    await Future.delayed(const Duration(milliseconds: 500));
    debugPrint('Cast service initialized');
  }

  Future<void> searchDevices() async {
    _castState.clearDevices();
    
    // 模拟搜索延迟
    await Future.delayed(const Duration(seconds: 1));
    
    // 模拟发现设备
    if (defaultTargetPlatform == TargetPlatform.android) {
      // 模拟Android设备发现DLNA和Chromecast设备
      _castState.addDevice(CastDevice(
        id: 'dlna-tv-001',
        name: '客厅智能电视',
        type: CastDeviceType.dlna,
        model: 'SmartTV X1',
        manufacturer: 'TV Manufacturer',
      ));
      
      _castState.addDevice(CastDevice(
        id: 'chromecast-001',
        name: '卧室Chromecast',
        type: CastDeviceType.chromecast,
        model: 'Chromecast Ultra',
        manufacturer: 'Google',
      ));
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // 模拟iOS设备发现AirPlay和Chromecast设备
      _castState.addDevice(CastDevice(
        id: 'airplay-tv-001',
        name: '客厅Apple TV',
        type: CastDeviceType.airplay,
        model: 'Apple TV 4K',
        manufacturer: 'Apple',
      ));
      
      _castState.addDevice(CastDevice(
        id: 'chromecast-002',
        name: '书房Chromecast',
        type: CastDeviceType.chromecast,
        model: 'Chromecast',
        manufacturer: 'Google',
      ));
    }
    
    // 模拟发现更多设备
    _simulatedSearchTimer = Timer(const Duration(seconds: 2), () {
      _castState.addDevice(CastDevice(
        id: 'presentation-001',
        name: '会议室投影仪',
        type: CastDeviceType.presentation,
        model: 'Projector Pro',
        manufacturer: 'Projector Inc.',
      ));
    });
  }

  Future<void> connectToDevice(CastDevice device) async {
    _castState.setConnecting();
    
    try {
      // 模拟连接延迟
      await Future.delayed(const Duration(seconds: 1));
      
      // 模拟连接成功
      _castState.setConnected(device);
      debugPrint('Connected to ${device.name}');
    } catch (e) {
      _castState.setError('连接失败: ${e.toString()}');
    }
  }

  Future<void> disconnect() async {
    try {
      // 模拟断开延迟
      await Future.delayed(const Duration(milliseconds: 500));
      
      _castState.setDisconnected();
      debugPrint('Disconnected from cast device');
    } catch (e) {
      _castState.setError('断开失败: ${e.toString()}');
    }
  }

  Future<void> startCasting(String mediaUrl, String title) async {
    if (_castState.castStatus.value != CastStatus.connected) {
      throw Exception("Not connected to any device");
    }

    try {
      // 模拟开始投屏延迟
      await Future.delayed(const Duration(seconds: 1));
      
      _castState.setPlaying();
      debugPrint('Started casting: $title');
    } catch (e) {
      _castState.setError('投屏失败: ${e.toString()}');
    }
  }

  Future<void> pauseCasting() async {
    if (_castState.castStatus.value != CastStatus.playing) {
      return;
    }

    try {
      // 模拟暂停延迟
      await Future.delayed(const Duration(milliseconds: 300));
      
      _castState.setPaused();
      debugPrint('Paused casting');
    } catch (e) {
      _castState.setError('暂停失败: ${e.toString()}');
    }
  }

  Future<void> resumeCasting() async {
    if (_castState.castStatus.value != CastStatus.paused) {
      return;
    }

    try {
      // 模拟继续延迟
      await Future.delayed(const Duration(milliseconds: 300));
      
      _castState.setPlaying();
      debugPrint('Resumed casting');
    } catch (e) {
      _castState.setError('继续失败: ${e.toString()}');
    }
  }

  void dispose() {
    _simulatedDeviceStream?.cancel();
    _simulatedSearchTimer?.cancel();
  }
}
