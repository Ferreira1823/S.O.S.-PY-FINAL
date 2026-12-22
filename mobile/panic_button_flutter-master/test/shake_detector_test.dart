import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:panic_button_flutter/services/shake_detector_service.dart';

void main() {
  late ShakeDetectorService shakeDetector;
  late StreamController<UserAccelerometerEvent> controller;

  setUp(() {
    shakeDetector = ShakeDetectorService();
    controller = StreamController<UserAccelerometerEvent>();
  });

  tearDown(() async {
    shakeDetector.stop();
    await controller.close();
  });

  test('triggers after three strong shakes inside the detection window', () async {
    var triggerCount = 0;
    shakeDetector.start(() => triggerCount++, stream: controller.stream);

    controller.add(UserAccelerometerEvent(35, 0, 0, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.add(UserAccelerometerEvent(0, 35, 0, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.add(UserAccelerometerEvent(0, 0, 35, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(triggerCount, 1);
  });

  test('does not trigger for accelerations below the threshold', () async {
    var triggerCount = 0;
    shakeDetector.start(() => triggerCount++, stream: controller.stream);

    for (var i = 0; i < 3; i++) {
      controller.add(UserAccelerometerEvent(25, 0, 0, DateTime.now()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    expect(triggerCount, 0);
  });

  test('resets the shake counter after the detection window expires', () async {
    var triggerCount = 0;
    shakeDetector.start(() => triggerCount++, stream: controller.stream);

    controller.add(UserAccelerometerEvent(40, 0, 0, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    controller.add(UserAccelerometerEvent(40, 0, 0, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.add(UserAccelerometerEvent(40, 0, 0, DateTime.now()));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(triggerCount, 0);
  });
}
