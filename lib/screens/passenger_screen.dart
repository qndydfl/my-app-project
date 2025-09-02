import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/app_state_provider.dart';
import '../widgets/naver_map_widget.dart';
import '../services/location_service.dart';

class PassengerScreen extends StatefulWidget {
  const PassengerScreen({super.key});

  @override
  State<PassengerScreen> createState() => _PassengerScreenState();
}

class _PassengerScreenState extends State<PassengerScreen> {
  final LocationService _locationService = LocationService();
  List<MapMarker> _nearbyDrivers = [];
  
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

  void _simulateNearbyDrivers() {
    final provider = Provider.of<AppStateProvider>(context, listen: false);
    final position = provider.currentPosition;
    
    if (position == null) return;

    // 시뮬레이션: 근처 드라이버들을 표시
    final driverMarkers = <MapMarker>[
      MapMarker(
        latitude: position.latitude + 0.001,
        longitude: position.longitude + 0.001,
        title: '드라이버 1',
        content: '5분 거리',
      ),
      MapMarker(
        latitude: position.latitude - 0.002,
        longitude: position.longitude + 0.003,
        title: '드라이버 2',
        content: '8분 거리',
      ),
    ];

    setState(() {
      _nearbyDrivers = driverMarkers;
    });
    
    // _mapKey.currentState?.addMarkers(_nearbyDrivers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('승객'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _simulateNearbyDrivers,
            tooltip: '근처 드라이버 찾기',
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildMapView(),
          _buildBottomSheet(),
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
          markers: _nearbyDrivers,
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

  Widget _buildBottomSheet() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: '출발지',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(Icons.flag, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: '목적지',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('차량을 요청했습니다')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    '차량 요청',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _locationService.stopLocationTracking();
    super.dispose();
  }
}
