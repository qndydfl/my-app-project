import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/app_state_provider.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/vehicle_selector.dart';
import '../widgets/naver_map_widget.dart';
import '../services/location_service.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  int _currentIndex = 0;
  final LocationService _locationService = LocationService();
  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (mounted) {
        final provider = Provider.of<AppStateProvider>(context, listen: false);
        provider.setCurrentPosition(position);
        _updateMapLocation(position);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('위치를 가져올 수 없습니다: $e')),
        );
      }
    }
  }

  void _updateMapLocation(Position position) {
    // WebView 기반 지도 위치 업데이트는 NaverMapWidget에서 처리
    // _mapKey.currentState?.updateLocation(position);
  }

  void _toggleTracking() async {
    if (_isTracking) {
      await _locationService.stopLocationTracking();
      setState(() {
        _isTracking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('위치 추적이 중지되었습니다')),
      );
    } else {
      await _locationService.startLocationTracking((position) {
        final provider = Provider.of<AppStateProvider>(context, listen: false);
        provider.setCurrentPosition(position);
        _updateMapLocation(position);
      });
      setState(() {
        _isTracking = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('위치 추적이 시작되었습니다')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('드라이버'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
            onPressed: _toggleTracking,
            tooltip: _isTracking ? '추적 중지' : '추적 시작',
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildMapView(),
          const ScheduleCalendar(),
          const VehicleSelector(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: '지도',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: '스케줄',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: '차량',
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        final position = provider.currentPosition;

        return NaverMapWidget(
          initialPosition: position,
          onMapReady: (controller) {
            // 지도 준비 완료
          },
          onMapTapped: (tappedPosition) {
            // 지도 탭 이벤트 처리
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _locationService.stopLocationTracking();
    super.dispose();
  }
}
