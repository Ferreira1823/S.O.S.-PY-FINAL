import 'dart:math';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:developer' as dev;

typedef VoidCallback = void Function();

class ShakeDetectorService {
  static final ShakeDetectorService _instance = ShakeDetectorService._internal();
  factory ShakeDetectorService() => _instance;
  ShakeDetectorService._internal();

  static const double _shakeThreshold = 30.0;
  static const int _minTimeBetweenShakesMs = 250;
  static const int _shakesRequired = 3;
  static const int _shakeWindowMs = 2500;
  static const int _cooldownMs = 8000;

  int _shakeCount = 0;
  int _lastShakeTime = 0;
  int _lastTriggerTime = 0;
  StreamSubscription<UserAccelerometerEvent>? _subscription;
  VoidCallback? _onShakeDetected;
  bool _isActive = false;

  void start(VoidCallback onShakeDetected, {Stream<UserAccelerometerEvent>? stream}) {
    if (_isActive) return;
    _isActive = true;
    _onShakeDetected = onShakeDetected;
    _shakeCount = 0;
    _lastShakeTime = 0;

    dev.log('ShakeDetector: started listening');
    _subscription = (stream ??
        userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval))
        .listen(
      _processAccelerometerEvent,
      onError: (Object error) => dev.log('ShakeDetector error: $error'),
    );
  }

  void stop() {
    _isActive = false;
    _subscription?.cancel();
    _subscription = null;
    _onShakeDetected = null;
    dev.log('ShakeDetector: stopped');
  }

  void _processAccelerometerEvent(UserAccelerometerEvent event) {
    final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    final now = DateTime.now().millisecondsSinceEpoch;

    if (_shakeCount > 0 && now - _lastShakeTime > _shakeWindowMs) {
      _shakeCount = 0;
    }

    if (magnitude <= _shakeThreshold) return;
    if (now - _lastShakeTime <= _minTimeBetweenShakesMs) return;

    _shakeCount++;
    _lastShakeTime = now;
    dev.log('ShakeDetector: $_shakeCount/$_shakesRequired');

    if (_shakeCount >= _shakesRequired) {
      if (now - _lastTriggerTime > _cooldownMs) {
        _lastTriggerTime = now;
        _shakeCount = 0;
        dev.log('ShakeDetector: emergency trigger');
        _onShakeDetected?.call();
      } else {
        _shakeCount = 0;
      }
    }
  }
}
