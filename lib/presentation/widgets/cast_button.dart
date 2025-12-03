import 'package:flutter/material.dart';
import 'package:l_ktv/core/cast/cast_manager.dart';
import 'package:l_ktv/core/cast/cast_state.dart';
import 'cast_device_list.dart';

class CastButton extends StatefulWidget {
  const CastButton({Key? key}) : super(key: key);

  @override
  State<CastButton> createState() => _CastButtonState();
}

class _CastButtonState extends State<CastButton> {
  final CastManager _castManager = CastManager();
  VoidCallback? _castStatusListener;

  @override
  void initState() {
    super.initState();
    _castStatusListener = () {
      setState(() {});
    };
    _castManager.castStatus.addListener(_castStatusListener!);
  }

  @override
  void dispose() {
    if (_castStatusListener != null) {
      _castManager.castStatus.removeListener(_castStatusListener!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _castManager.castStatus.value;
    final isConnected = status == CastStatus.connected || 
                        status == CastStatus.playing || 
                        status == CastStatus.paused;

    return IconButton(
      icon: Icon(
        isConnected ? Icons.cast_connected : Icons.cast,
        color: isConnected ? Colors.amber : Colors.white,
        size: 24,
      ),
      onPressed: () => _onCastButtonPressed(context),
      tooltip: isConnected ? '断开投屏' : '连接投屏设备',
    );
  }

  void _onCastButtonPressed(BuildContext context) {
    final status = _castManager.castStatus.value;
    
    if (status == CastStatus.connected || 
        status == CastStatus.playing || 
        status == CastStatus.paused) {
      // 已连接，显示控制选项
      _showCastControlDialog(context);
    } else {
      // 未连接，显示设备列表
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (context) => const CastDeviceList(),
      );
    }
  }

  void _showCastControlDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('投屏控制'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('当前设备: ${_castManager.currentDevice?.name ?? '未知'}'),
            const SizedBox(height: 16),
            Text('状态: ${_getStatusText(_castManager.castStatus.value)}'),
          ],
        ),
        actions: [
          if (_castManager.castStatus.value == CastStatus.playing) 
            TextButton(
              onPressed: () {
                _castManager.pauseCasting();
                Navigator.pop(context);
              },
              child: const Text('暂停'),
            ),
          if (_castManager.castStatus.value == CastStatus.paused) 
            TextButton(
              onPressed: () {
                _castManager.resumeCasting();
                Navigator.pop(context);
              },
              child: const Text('继续'),
            ),
          TextButton(
            onPressed: () {
              _castManager.disconnect();
              Navigator.pop(context);
            },
            child: const Text('断开连接'),
          ),
        ],
      ),
    );
  }

  String _getStatusText(CastStatus status) {
    switch (status) {
      case CastStatus.connected:
        return '已连接';
      case CastStatus.playing:
        return '播放中';
      case CastStatus.paused:
        return '已暂停';
      default:
        return '未知';
    }
  }
}
