import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light/light.dart';

class BookSensorService {
  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _lightSub;

  // LIGHT SENSOR
  void startLightSensor(Function(bool) onLightChange) {
    _lightSub?.cancel();
    _lightSub = Light().lightSensorStream.listen((int lux) {
      onLightChange(lux < 20);
    });
  }

  void startShuffle(Function() onShuffle) {
    _accelSub?.cancel();
    _accelSub = accelerometerEventStream().listen((event) {
      double force = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      if (force > 30) onShuffle();
    });
  }

  void startGyroscopeScroll(Function(double) onTilt) {
    _gyroSub?.cancel();
    _gyroSub = gyroscopeEventStream().listen((event) {
      if (event.y.abs() > 0.5) {
        onTilt(event.y);
      }
    });
  }

  void stopListening() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _lightSub?.cancel();
  }
}
