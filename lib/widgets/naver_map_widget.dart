import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:geolocator/geolocator.dart';

class NaverMapWidget extends StatefulWidget {
  final Position? initialPosition;
  final List<MapMarker> markers;
  final Function(Position)? onMapTapped;
  final Function(WebViewController)? onMapReady;

  const NaverMapWidget({
    super.key,
    this.initialPosition,
    this.markers = const [],
    this.onMapTapped,
    this.onMapReady,
  });

  @override
  State<NaverMapWidget> createState() => _NaverMapWidgetState();
}

class _NaverMapWidgetState extends State<NaverMapWidget> {
  late WebViewController _controller;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoaded = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoaded = true;
            });
            widget.onMapReady?.call(_controller);
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView 로드 오류: ${error.description}');
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          print('JavaScript 메시지: ${message.message}');
          
          if (message.message == 'map_ready') {
            print('네이버 지도 로드 완료!');
            return;
          }
          
          final data = message.message.split(',');
          if (data.length == 2) {
            final lat = double.tryParse(data[0]);
            final lng = double.tryParse(data[1]);
            if (lat != null && lng != null) {
              widget.onMapTapped?.call(Position(
                latitude: lat,
                longitude: lng,
                timestamp: DateTime.now(),
                accuracy: 0,
                altitude: 0,
                heading: 0,
                speed: 0,
                speedAccuracy: 0,
                altitudeAccuracy: 0,
                headingAccuracy: 0,
              ));
            }
          }
        },
      )
      ..loadHtmlString(_generateMapHtml());
  }

  String _generateMapHtml() {
    final lat = widget.initialPosition?.latitude ?? 37.5665;
    final lng = widget.initialPosition?.longitude ?? 126.9780;

    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no">
    <title>Naver Map</title>
    <style>
        body, html { 
            margin: 0; 
            padding: 0; 
            width: 100%; 
            height: 100%; 
            overflow: hidden;
        }
        #map { 
            width: 100%; 
            height: 100vh; 
            min-height: 400px;
        }
        #loading {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-family: Arial, sans-serif;
            color: #666;
        }
    </style>
</head>
<body>
    <div id="loading">지도 로딩 중...</div>
    <div id="map"></div>
    <script type="text/javascript" src="https://oapi.map.naver.com/openapi/v3/maps.js?ncpClientId=swlkdo80if"></script>
    <script>
        // 네이버 지도 API 로드 확인
        function initMap() {
            try {
                var map = new naver.maps.Map('map', {
                    center: new naver.maps.LatLng($lat, $lng),
                    zoom: 15,
                    mapTypeControl: true,
                    mapTypeControlOptions: {
                        style: naver.maps.MapTypeControlStyle.BUTTON,
                        position: naver.maps.Position.TOP_RIGHT
                    },
                    zoomControl: true,
                    zoomControlOptions: {
                        style: naver.maps.ZoomControlStyle.SMALL,
                        position: naver.maps.Position.TOP_LEFT
                    }
                });
                
                // 로딩 메시지 숨기기
                document.getElementById('loading').style.display = 'none';
                
                // Flutter에 지도 로드 완료 알림
                if (window.FlutterChannel) {
                    FlutterChannel.postMessage('map_ready');
                }

                var markers = [];

                function addMarker(lat, lng, title, content) {
                    var marker = new naver.maps.Marker({
                        position: new naver.maps.LatLng(lat, lng),
                        map: map,
                        title: title
                    });

                    if (content) {
                        var infoWindow = new naver.maps.InfoWindow({
                            content: content
                        });

                        naver.maps.Event.addListener(marker, "click", function(e) {
                            if (infoWindow.getMap()) {
                                infoWindow.close();
                            } else {
                                infoWindow.open(map, marker);
                            }
                        });
                    }

                    markers.push(marker);
                    return marker;
                }

                function clearMarkers() {
                    for (var i = 0; i < markers.length; i++) {
                        markers[i].setMap(null);
                    }
                    markers = [];
                }

                function moveToLocation(lat, lng) {
                    map.setCenter(new naver.maps.LatLng(lat, lng));
                }

                // 지도 클릭 이벤트
                naver.maps.Event.addListener(map, 'click', function(e) {
                    var lat = e.coord.lat();
                    var lng = e.coord.lng();
                    if (window.FlutterChannel) {
                        FlutterChannel.postMessage(lat + ',' + lng);
                    }
                });

                // 초기 마커 추가 (현재 위치)
                addMarker($lat, $lng, '현재 위치', '<div style="padding:10px;">현재 위치입니다.</div>');
                
                // 전역 함수로 등록
                window.addMarker = addMarker;
                window.clearMarkers = clearMarkers;
                window.moveToLocation = moveToLocation;
                
            } catch (error) {
                console.error('네이버 지도 초기화 오류:', error);
                document.getElementById('loading').innerHTML = '지도 로드 실패: ' + error.message;
            }
        }
        
        // API 로드 후 지도 초기화
        if (typeof naver !== 'undefined' && naver.maps) {
            initMap();
        } else {
            // API 로드 대기
            var checkInterval = setInterval(function() {
                if (typeof naver !== 'undefined' && naver.maps) {
                    clearInterval(checkInterval);
                    initMap();
                }
            }, 100);
            
            // 10초 후 타임아웃
            setTimeout(function() {
                clearInterval(checkInterval);
                if (typeof naver === 'undefined' || !naver.maps) {
                    document.getElementById('loading').innerHTML = '네이버 지도 API 로드 실패';
                }
            }, 10000);
        }
    </script>
</body>
</html>
''';
  }

  void updateLocation(Position position) {
    if (_isLoaded) {
      _controller.runJavaScript('''
        clearMarkers();
        addMarker(${position.latitude}, ${position.longitude}, '현재 위치', '<div style="padding:10px;">현재 위치입니다.</div>');
        moveToLocation(${position.latitude}, ${position.longitude});
      ''');
    }
  }

  void addMarkers(List<MapMarker> markers) {
    if (_isLoaded) {
      _controller.runJavaScript('clearMarkers();');
      for (final marker in markers) {
        _controller.runJavaScript('''
          addMarker(${marker.latitude}, ${marker.longitude}, '${marker.title}', '<div style="padding:10px;">${marker.content}</div>');
        ''');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (!_isLoaded)
          const Center(
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }
}

class MapMarker {
  final double latitude;
  final double longitude;
  final String title;
  final String content;

  const MapMarker({
    required this.latitude,
    required this.longitude,
    required this.title,
    required this.content,
  });
}
