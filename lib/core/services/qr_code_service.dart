/// 二维码服务
/// 用于生成房间二维码和处理扫码登录逻辑

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QRCodeService {
  static final QRCodeService _instance = QRCodeService._privateConstructor();
  factory QRCodeService() => _instance;
  QRCodeService._privateConstructor();

  static const MethodChannel _channel = MethodChannel('qr_code_generator');
  
  // 生成房间二维码
  Future<Uint8List?> generateRoomQRCode({
    required String roomId,
    required String roomName,
    required String serverUrl,
    int size = 200,
  }) async {
    try {
      // 生成房间会话ID
      final sessionId = _generateSessionId();
      
      // 保存房间信息到本地存储
      await _saveRoomInfo(roomId, roomName, sessionId);
      
      // 构建二维码内容
      final qrContent = json.encode({
        'type': 'ktv_room',
        'roomId': roomId,
        'roomName': roomName,
        'sessionId': sessionId,
        'serverUrl': serverUrl,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      
      // 调用原生方法生成二维码
      final result = await _channel.invokeMethod<Uint8List>('generateQRCode', {
        'content': qrContent,
        'size': size,
        'margin': 1,
        'colorDark': Colors.black.value,
        'colorLight': Colors.white.value,
      });
      
      return result;
    } catch (e) {
      print('生成二维码失败: $e');
      // 如果原生方法失败，返回一个占位图像
      return _getPlaceholderQRCode();
    }
  }
  
  // 验证扫码登录
  Future<bool> verifyScanLogin(String sessionId, String deviceId) async {
    try {
      // 获取房间信息
      final roomInfo = await _getRoomInfo();
      if (roomInfo == null || roomInfo['sessionId'] != sessionId) {
        return false;
      }
      
      // 保存已连接的设备信息
      await _saveConnectedDevice(deviceId);
      
      return true;
    } catch (e) {
      print('验证扫码登录失败: $e');
      return false;
    }
  }
  
  // 获取房间信息
  Future<Map<String, dynamic>?> getRoomInfo() async {
    return await _getRoomInfo();
  }
  
  // 获取已连接的设备列表
  Future<List<String>> getConnectedDevices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final devicesJson = prefs.getString('connected_devices');
      if (devicesJson != null) {
        return List<String>.from(json.decode(devicesJson));
      }
      return [];
    } catch (e) {
      print('获取已连接设备列表失败: $e');
      return [];
    }
  }
  
  // 生成会话ID
  String _generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecondsSinceEpoch;
    final data = '$timestamp-$random-${DateTime.now().timeZoneOffset}';
    final digest = sha256.convert(utf8.encode(data));
    return digest.toString().substring(0, 16);
  }
  
  // 保存房间信息
  Future<void> _saveRoomInfo(String roomId, String roomName, String sessionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roomInfo = {
        'roomId': roomId,
        'roomName': roomName,
        'sessionId': sessionId,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString('room_info', json.encode(roomInfo));
    } catch (e) {
      print('保存房间信息失败: $e');
    }
  }
  
  // 获取房间信息
  Future<Map<String, dynamic>?> _getRoomInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roomJson = prefs.getString('room_info');
      if (roomJson != null) {
        return Map<String, dynamic>.from(json.decode(roomJson));
      }
      return null;
    } catch (e) {
      print('获取房间信息失败: $e');
      return null;
    }
  }
  
  // 保存已连接的设备
  Future<void> _saveConnectedDevice(String deviceId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final devicesJson = prefs.getString('connected_devices');
      List<String> devices = [];
      
      if (devicesJson != null) {
        devices = List<String>.from(json.decode(devicesJson));
      }
      
      if (!devices.contains(deviceId)) {
        devices.add(deviceId);
        await prefs.setString('connected_devices', json.encode(devices));
      }
    } catch (e) {
      print('保存已连接设备失败: $e');
    }
  }
  
  // 获取占位二维码图像
  Future<Uint8List> _getPlaceholderQRCode() async {
    // 在实际应用中，这里应该返回一个默认的二维码图像
    // 或者使用其他Flutter库生成二维码
    return Uint8List(0);
  }
  
  // 清除房间信息
  Future<void> clearRoomInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('room_info');
      await prefs.remove('connected_devices');
    } catch (e) {
      print('清除房间信息失败: $e');
    }
  }
}