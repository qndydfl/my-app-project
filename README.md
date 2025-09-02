# CarFull - 차량 공유 서비스 앱

CarFull은 Flutter로 개발된 차량 공유/택시 서비스 애플리케이션입니다. 드라이버와 승객을 연결하여 효율적인 교통 서비스를 제공합니다.

## 🚗 주요 기능

### 1. 사용자 모드 선택
- **드라이버 모드**: 차량을 운행하여 승객을 운송
- **승객 모드**: 목적지까지 편리한 이동 서비스 이용

### 2. 지도 기능 (네이버 지도 통합)
- 실시간 GPS 위치 표시
- 드라이버 위치 추적 (3-5초 간격)
- 차량 아이콘 및 마커 표시
- 근처 드라이버 검색 및 표시
- 한국 지역 최적화된 정확한 지도 데이터

### 3. 스케줄 관리
- 직관적인 달력 UI
- 날짜 및 시간 선택
- 예약 정보 로컬 저장
- 스케줄 추가/수정/삭제

### 4. 차량 관리
- 차량 모델 및 번호 등록
- 차량 종류별 아이콘 (승용차, SUV, 트럭, 밴)
- 다중 차량 관리
- 선택된 차량 정보 표시

### 5. 실시간 위치 추적
- 백그라운드 위치 추적
- 서버 연동 준비 (시뮬레이션 포함)
- 권한 관리 시스템

## 📱 화면 구성

### 모드 선택 화면
- 드라이버/승객 모드 선택
- 친환경 테마의 모던한 UI

### 드라이버 화면
- **지도 탭**: 네이버 지도와 실시간 위치 표시
- **스케줄 탭**: 달력을 통한 일정 관리
- **차량 탭**: 차량 정보 관리

### 승객 화면
- 지도에서 현재 위치 및 근처 드라이버 확인
- 출발지/목적지 입력
- 차량 요청 기능

## 🛠 기술 스택

- **Framework**: Flutter 3.9+
- **지도**: 네이버 지도 API (WebView 기반)
- **웹뷰**: WebView Flutter
- **위치 서비스**: Geolocator, Location
- **달력**: Table Calendar
- **상태 관리**: Provider
- **로컬 저장소**: SharedPreferences
- **권한 관리**: Permission Handler

## 📋 설치 및 실행

### 사전 요구사항
- Flutter SDK 3.9 이상
- Android Studio / Xcode
- 네이버 클라우드 플랫폼 지도 API 클라이언트 ID

### 1. 저장소 클론
\`\`\`bash
git clone [repository_url]
cd carfull
\`\`\`

### 2. 패키지 설치
\`\`\`bash
flutter pub get
\`\`\`

### 3. 네이버 지도 API 설정
[API_SETUP.md](./API_SETUP.md) 파일의 지침을 따라 네이버 지도 API 클라이언트 ID를 설정하세요.

### 4. 앱 실행
\`\`\`bash
flutter run
\`\`\`

## 🔐 권한

앱은 다음 권한들을 사용합니다:

### Android
- `ACCESS_FINE_LOCATION`: 정확한 위치 정보
- `ACCESS_COARSE_LOCATION`: 대략적인 위치 정보
- `ACCESS_BACKGROUND_LOCATION`: 백그라운드 위치 추적
- `INTERNET`: 네트워크 통신

### iOS
- `NSLocationWhenInUseUsageDescription`: 앱 사용 중 위치 정보
- `NSLocationAlwaysAndWhenInUseUsageDescription`: 항상 위치 정보 접근
- `NSLocationAlwaysUsageDescription`: 백그라운드 위치 정보

## 📁 프로젝트 구조

\`\`\`
lib/
├── main.dart                    # 앱 진입점
├── providers/
│   └── app_state_provider.dart  # 상태 관리
├── screens/
│   ├── mode_selection_screen.dart   # 모드 선택 화면
│   ├── driver_screen.dart          # 드라이버 화면
│   └── passenger_screen.dart       # 승객 화면
├── widgets/
│   ├── schedule_calendar.dart      # 스케줄 달력 위젯
│   ├── vehicle_selector.dart       # 차량 선택 위젯
│   └── naver_map_widget.dart       # 네이버 지도 웹뷰 위젯
└── services/
    └── location_service.dart       # 위치 서비스
\`\`\`

## 🗺️ 네이버 지도 특징

### 장점
- ✅ **한국 최적화**: 한국 지역 도로 및 건물 정보가 가장 정확
- ✅ **실시간 교통**: 실시간 교통 정보 및 우회 경로 제공
- ✅ **상세한 POI**: 음식점, 주유소, 주차장 등 상세 정보
- ✅ **WebView 기반**: 크로스 플랫폼 호환성 및 쉬운 유지보수
- ✅ **무료 사용량**: 일 50,000회 무료 API 호출 제공

### WebView 기반 구현 이유
- Native SDK 대신 WebView를 선택한 이유:
  - 📱 **크로스 플랫폼**: iOS/Android 동일한 코드
  - 🔄 **업데이트 용이**: 웹 API 업데이트 즉시 반영
  - 🛠️ **개발 효율성**: 네이티브 SDK 설정 복잡성 제거
  - 🎨 **UI 일관성**: 웹과 동일한 지도 스타일

## 🎯 향후 개발 계획

- [ ] 서버 API 연동
- [ ] 실시간 채팅 기능
- [ ] 결제 시스템 통합
- [ ] 차량 등급별 요금 시스템
- [ ] 푸시 알림
- [ ] 사용자 평가 시스템
- [ ] 경로 최적화
- [ ] 네이버 Directions API 연동 (경로 안내)
- [ ] 지오코딩 API 연동 (주소 검색)

## 📄 라이선스

이 프로젝트는 MIT 라이선스 하에 배포됩니다.

## 🤝 기여

버그 리포트, 기능 제안, 풀 리퀘스트를 환영합니다!

---

**CarFull** - 더 나은 교통 서비스를 위한 첫 걸음 🚗💚
