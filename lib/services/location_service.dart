import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  
  /// 현재 위치를 가져옵니다
  Future<Position> getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // 위치 서비스가 활성화되어 있는지 확인
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // 시뮬레이터나 위치 서비스 비활성화 시 기본 위치 반환
        print('위치 서비스 비활성화됨 - 기본 위치 사용');
        return _getDefaultPosition();
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('위치 권한 거부됨 - 기본 위치 사용');
          return _getDefaultPosition();
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        print('위치 권한 영구 거부됨 - 기본 위치 사용');
        return _getDefaultPosition();
      }

      // 실제 위치 가져오기 시도
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('위치 가져오기 실패: $e - 기본 위치 사용');
      return _getDefaultPosition();
    }
  }

  /// 기본 위치 반환 (서울 시청)
  Position _getDefaultPosition() {
    return Position(
      latitude: 37.5665,
      longitude: 126.9780,
      timestamp: DateTime.now(),
      accuracy: 0.0,
      altitude: 0.0,
      heading: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
      altitudeAccuracy: 0.0,
      headingAccuracy: 0.0,
    );
  }

  /// 실시간 위치 추적을 시작합니다
  Future<void> startLocationTracking(Function(Position) onLocationUpdate) async {
    try {
      // 먼저 권한 확인
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        // 권한이 없으면 시뮬레이션 모드로 실행
        _startSimulationTracking(onLocationUpdate);
        return;
      }

      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // 10미터마다 업데이트
      );

      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen(
        (Position position) {
          onLocationUpdate(position);
        },
        onError: (error) {
          print('위치 추적 오류: $error - 시뮬레이션 모드로 전환');
          _startSimulationTracking(onLocationUpdate);
        },
      );
    } catch (e) {
      print('위치 추적 시작 실패: $e - 시뮬레이션 모드로 전환');
      _startSimulationTracking(onLocationUpdate);
    }
  }

  /// 시뮬레이션 위치 추적 (시뮬레이터용)
  void _startSimulationTracking(Function(Position) onLocationUpdate) {
    // 기본 위치에서 약간씩 변화하는 시뮬레이션
    Timer.periodic(const Duration(seconds: 5), (timer) {
      final basePosition = _getDefaultPosition();
      final random = DateTime.now().millisecond / 1000.0;
      
      final simulatedPosition = Position(
        latitude: basePosition.latitude + (random * 0.001 - 0.0005), // ±0.0005도 변화
        longitude: basePosition.longitude + (random * 0.001 - 0.0005),
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );
      
      onLocationUpdate(simulatedPosition);
    });
  }

  /// 위치 추적을 중지합니다
  Future<void> stopLocationTracking() async {
    await _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  /// 두 위치 간의 거리를 계산합니다 (미터 단위)
  double calculateDistance(Position pos1, Position pos2) {
    return Geolocator.distanceBetween(
      pos1.latitude,
      pos1.longitude,
      pos2.latitude,
      pos2.longitude,
    );
  }

  /// 위치를 서버에 전송합니다 (시뮬레이션)
  Future<void> sendLocationToServer(Position position) async {
    // 실제 구현에서는 HTTP 요청을 보냅니다
    // TODO: 서버에 위치 정보 전송 로직 구현
    
    // 시뮬레이션을 위한 지연
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// 서버에서 근처 드라이버 위치를 가져옵니다 (시뮬레이션)
  Future<List<Position>> getNearbyDrivers(Position userPosition) async {
    // 시뮬레이션을 위한 지연
    await Future.delayed(const Duration(seconds: 1));
    
    // 시뮬레이션: 근처 드라이버들의 위치
    return [
      Position(
        latitude: userPosition.latitude + 0.001,
        longitude: userPosition.longitude + 0.001,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      ),
      Position(
        latitude: userPosition.latitude - 0.002,
        longitude: userPosition.longitude + 0.003,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      ),
    ];
  }
}
