# CarFull - 네이버 지도 API 설정 가이드

CarFull 앱을 실행하기 위해서는 네이버 클라우드 플랫폼의 지도 API 클라이언트 ID가 필요합니다.

## 1. 네이버 클라우드 플랫폼에서 애플리케이션 등록

1. [네이버 클라우드 플랫폼](https://www.ncloud.com/)에 접속하여 회원가입/로그인합니다.
2. **콘솔 > AI·Application Service > Maps**로 이동합니다.
3. **Application 등록**을 클릭합니다.
4. 애플리케이션 이름을 입력하고 **Web Dynamic Map** 서비스를 선택합니다.
5. 웹 서비스 URL에 `http://localhost` 또는 실제 서비스 도메인을 입력합니다.
6. 등록이 완료되면 **인증 정보**에서 클라이언트 ID를 확인할 수 있습니다.

## 2. 추가 서비스 (선택사항)

필요에 따라 다음 서비스들도 활성화할 수 있습니다:

- **Geocoding API**: 주소 검색 기능
- **Direction 5 API**: 경로 안내 기능
- **Reverse Geocoding API**: 좌표를 주소로 변환

## 3. Android 설정

Android 설정은 이미 완료되어 있습니다. 필요시 `android/app/src/main/AndroidManifest.xml` 파일에서 확인할 수 있습니다:

```xml
<!-- 위치 권한 -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## 4. iOS 설정

iOS 설정도 이미 완료되어 있습니다. `ios/Runner/Info.plist` 파일에서 확인할 수 있습니다:

```xml
<!-- 위치 권한 -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>CarFull 앱이 차량 위치를 표시하고 경로를 안내하기 위해 위치 정보가 필요합니다.</string>
```

## 5. 네이버 지도 클라이언트 ID 설정

발급받은 클라이언트 ID를 다음 파일에 설정해야 합니다:

### 웹뷰 지도 설정
`lib/widgets/naver_map_widget.dart` 파일에서 다음 부분을 수정합니다:

```javascript
<script type="text/javascript" src="https://oapi.map.naver.com/openapi/v3/maps.js?ncpClientId=YOUR_CLIENT_ID"></script>
```

`YOUR_CLIENT_ID` 부분을 발급받은 실제 클라이언트 ID로 교체합니다.

## 6. 보안 주의사항

- **절대로** 클라이언트 ID를 Git 저장소에 커밋하지 마세요.
- 네이버 클라우드 플랫폼에서 다음 보안 설정을 권장합니다:
  - 웹 서비스 URL 제한
  - HTTP Referer 제한
  - 사용량 모니터링

## 7. 환경별 클라이언트 ID 관리 (권장)

보안을 위해 환경변수를 사용할 수 있습니다:

1. `.env` 파일 생성:
```
NAVER_CLIENT_ID=your_actual_client_id_here
```

2. `.gitignore`에 `.env` 추가
3. 앱에서 환경변수 읽어서 사용

## 8. 대안: WebView 기반 지도

현재 구현은 WebView를 통해 네이버 지도 웹 API를 사용합니다. 이는 다음과 같은 장점이 있습니다:

- ✅ 설정이 간단함
- ✅ 웹 API의 모든 기능 사용 가능
- ✅ 한국 지도 데이터의 정확성
- ✅ 크로스 플랫폼 호환성

---

클라이언트 ID 설정이 완료되면 `flutter run` 명령어로 앱을 실행할 수 있습니다.
