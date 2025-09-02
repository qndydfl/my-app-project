import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  
  /// 현재 위치를 가져옵니다
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 위치 서비스가 활성화되어 있는지 확인
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('위치 서비스가 비활성화되어 있습니다.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('위치 권한이 거부되었습니다.');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('위치 권한이 영구적으로 거부되었습니다. 설정에서 권한을 허용해주세요.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// 실시간 위치 추적을 시작합니다
  Future<void> startLocationTracking(Function(Position) onLocationUpdate) async {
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
    );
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
