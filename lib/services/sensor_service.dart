import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../core/utils/constants.dart';

enum AccidentState { none, possible, detected }

class SensorSnapshot {
  final double impactForce;
  final double rotationForce;
  final double speedDelta;
  final double inactivitySeconds;
  final String dataSource;

  SensorSnapshot({
    required this.impactForce,
    required this.rotationForce,
    required this.speedDelta,
    required this.inactivitySeconds,
    this.dataSource = 'phone_sensors',
  });
}

class SensorService {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _gpsSub;
  Timer? _analysisTimer;

  // Sliding window data
  final List<double> _accelMagnitudes = [];
  final List<double> _gyroMagnitudes = [];
  final List<double> _speeds = [];
  
  DateTime? _timeOfImpact;
  double _peakImpact = 0;
  double _peakRotation = 0;
  double _maxSpeedBeforeImpact = 0;
  
  final _stateController = StreamController<AccidentState>.broadcast();
  Stream<AccidentState> get accidentStateStream => _stateController.stream;

  AccidentState _currentState = AccidentState.none;
  
  Future<void> init() async {
    // Request location permissions for GPS speed
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    _accelSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      double mag = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      _accelMagnitudes.add(mag);
      if (_accelMagnitudes.length > 50) _accelMagnitudes.removeAt(0); // keep last ~1s
    });

    _gyroSub = gyroscopeEventStream().listen((GyroscopeEvent event) {
      double mag = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      _gyroMagnitudes.add(mag);
      if (_gyroMagnitudes.length > 50) _gyroMagnitudes.removeAt(0);
    });

    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
    ).listen((Position position) {
      // position.speed is m/s. Convert to km/h
      double speedKmh = position.speed * 3.6;
      _speeds.add(speedKmh);
      if (_speeds.length > 10) _speeds.removeAt(0); // keep last ~10s
    });

    _analysisTimer = Timer.periodic(const Duration(milliseconds: 500), (_) => _analyze());
  }

  void _analyze() {
    if (_accelMagnitudes.isEmpty) return;
    
    double currentMag = _accelMagnitudes.last;
    double currentGyro = _gyroMagnitudes.isNotEmpty ? _gyroMagnitudes.last : 0;
    double currentSpeed = _speeds.isNotEmpty ? _speeds.last : 0;

    // Track peak speed to calculate drop
    if (_timeOfImpact == null && currentSpeed > _maxSpeedBeforeImpact) {
      _maxSpeedBeforeImpact = currentSpeed;
    }

    int triggers = 0;

    // 1. Impact check
    if (currentMag > AppConstants.impactThreshold || _peakImpact > AppConstants.impactThreshold) {
      if (currentMag > _peakImpact) _peakImpact = currentMag;
      if (_timeOfImpact == null) _timeOfImpact = DateTime.now();
      triggers++;
    }

    // 2. Rotation check
    if (currentGyro > AppConstants.rotationThreshold || _peakRotation > AppConstants.rotationThreshold) {
      if (currentGyro > _peakRotation) _peakRotation = currentGyro;
      triggers++;
    }

    // 3. Speed drop check
    double speedDrop = _maxSpeedBeforeImpact - currentSpeed;
    if (speedDrop > AppConstants.speedDropThreshold) {
      triggers++;
    }

    // 4. Inactivity check (post-impact)
    double inactivityDur = 0;
    if (_timeOfImpact != null) {
      inactivityDur = DateTime.now().difference(_timeOfImpact!).inMilliseconds / 1000.0;
      if (inactivityDur >= 3.0) { // Check if variance is low after 3s
        // Calculate variance of last N samples
        double sum = _accelMagnitudes.fold(0, (p, c) => p + c);
        double mean = sum / _accelMagnitudes.length;
        double variance = _accelMagnitudes.fold(0.0, (p, c) => p + pow(c - mean, 2)) / _accelMagnitudes.length;
        
        if (variance < AppConstants.inactivityThreshold) {
          triggers++;
        }
      }
    }

    AccidentState newState = AccidentState.none;
    if (triggers >= 3) {
      newState = AccidentState.detected;
    } else if (triggers >= 1) {
      newState = AccidentState.possible;
    }

    if (newState != _currentState) {
      _currentState = newState;
      _stateController.add(newState);
    }
  }

  SensorSnapshot getSnapshot() {
    double speedDrop = _maxSpeedBeforeImpact - (_speeds.isNotEmpty ? _speeds.last : 0);
    double inactivityDur = _timeOfImpact != null 
        ? DateTime.now().difference(_timeOfImpact!).inMilliseconds / 1000.0 
        : 0;
        
    return SensorSnapshot(
      impactForce: _peakImpact,
      rotationForce: _peakRotation,
      speedDelta: speedDrop < 0 ? 0 : speedDrop,
      inactivitySeconds: inactivityDur,
    );
  }

  void reset() {
    _timeOfImpact = null;
    _peakImpact = 0;
    _peakRotation = 0;
    _maxSpeedBeforeImpact = 0;
    _currentState = AccidentState.none;
    _stateController.add(AccidentState.none);
  }

  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _gpsSub?.cancel();
    _analysisTimer?.cancel();
    _stateController.close();
  }
}
