import 'package:flutter/foundation.dart';
import 'cast_device.dart';

enum CastStatus {
  disconnected,
  connecting,
  connected,
  playing,
  paused,
  error,
}

class CastState {
  final ValueNotifier<CastStatus> _castStatus = ValueNotifier(CastStatus.disconnected);
  final ValueNotifier<List<CastDevice>> _availableDevices = ValueNotifier([]);
  final ValueNotifier<String?> _errorMessage = ValueNotifier(null);
  CastDevice? _currentDevice;

  ValueNotifier<CastStatus> get castStatus => _castStatus;
  ValueNotifier<List<CastDevice>> get availableDevices => _availableDevices;
  ValueNotifier<String?> get errorMessage => _errorMessage;
  CastDevice? get currentDevice => _currentDevice;

  void setDisconnected() {
    _castStatus.value = CastStatus.disconnected;
    _currentDevice = null;
    _errorMessage.value = null;
  }

  void setConnecting() {
    _castStatus.value = CastStatus.connecting;
    _errorMessage.value = null;
  }

  void setConnected(CastDevice device) {
    _castStatus.value = CastStatus.connected;
    _currentDevice = device;
    _errorMessage.value = null;
  }

  void setPlaying() {
    _castStatus.value = CastStatus.playing;
    _errorMessage.value = null;
  }

  void setPaused() {
    _castStatus.value = CastStatus.paused;
    _errorMessage.value = null;
  }

  void setError(String message) {
    _castStatus.value = CastStatus.error;
    _errorMessage.value = message;
  }

  void addDevice(CastDevice device) {
    if (!_availableDevices.value.any((d) => d.id == device.id)) {
      _availableDevices.value = [..._availableDevices.value, device];
    }
  }

  void clearDevices() {
    _availableDevices.value = [];
  }
}
