import 'package:flutter/material.dart';
import 'package:l_ktv/core/cast/cast_manager.dart';
import 'package:l_ktv/core/cast/cast_device.dart';
import 'package:l_ktv/core/cast/cast_state.dart';

class CastDeviceList extends StatefulWidget {
  const CastDeviceList({Key? key}) : super(key: key);

  @override
  State<CastDeviceList> createState() => _CastDeviceListState();
}

class _CastDeviceListState extends State<CastDeviceList> {
  final CastManager _castManager = CastManager();
  VoidCallback? _devicesListener;
  VoidCallback? _statusListener;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    _devicesListener = () {
      setState(() {
        _isLoading = false;
      });
    };
    _castManager.availableDevices.addListener(_devicesListener!);
    
    _statusListener = () {
      final status = _castManager.castStatus.value;
      if (status == CastStatus.connected || status == CastStatus.error) {
        Navigator.pop(context);
      }
    };
    _castManager.castStatus.addListener(_statusListener!);
    
    // 初始化并搜索设备
    _initializeAndSearch();
  }

  @override
  void dispose() {
    if (_devicesListener != null) {
      _castManager.availableDevices.removeListener(_devicesListener!);
    }
    if (_statusListener != null) {
      _castManager.castStatus.removeListener(_statusListener!);
    }
    super.dispose();
  }

  Future<void> _initializeAndSearch() async {
    try {
      await _castManager.initialize();
      await _castManager.searchDevices();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('初始化投屏服务失败: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            '选择投屏设备',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const Divider(height: 1),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          )
        else if (_castManager.availableDevices.value.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('未发现可用设备，请检查网络连接'),
          )
        else
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _castManager.availableDevices.value.length,
              itemBuilder: (context, index) {
                final device = _castManager.availableDevices.value[index];
                return ListTile(
                  leading: _getDeviceIcon(device.type),
                  title: Text(device.name),
                  subtitle: Text(_getDeviceTypeText(device.type)),
                  onTap: () => _connectToDevice(device),
                );
              },
            ),
          ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
            [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });
                  _castManager.searchDevices();
                },
                child: const Text('刷新'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _getDeviceIcon(CastDeviceType type) {
    switch (type) {
      case CastDeviceType.chromecast:
        return const Icon(Icons.cast, color: Colors.blue);
      case CastDeviceType.dlna:
        return const Icon(Icons.tv, color: Colors.green);
      case CastDeviceType.airplay:
        return const Icon(Icons.wifi_tethering, color: Colors.grey);
      case CastDeviceType.presentation:
        return const Icon(Icons.display_settings, color: Colors.orange);
      default:
        return const Icon(Icons.device_unknown, color: Colors.grey);
    }
  }

  String _getDeviceTypeText(CastDeviceType type) {
    switch (type) {
      case CastDeviceType.chromecast:
        return 'Chromecast设备';
      case CastDeviceType.dlna:
        return 'DLNA设备';
      case CastDeviceType.airplay:
        return 'AirPlay设备';
      case CastDeviceType.presentation:
        return '演示显示器';
      default:
        return '未知设备';
      
    }
  }

  Future<void> _connectToDevice(CastDevice device) async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      await _castManager.connectToDevice(device);
      // 连接成功后显示成功消息
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已连接到 ${device.name}')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('连接设备失败: $e')),
        );
      }
    }
  }
}
