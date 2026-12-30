# Immortal Snail

Project page: https://imjaeseokk.github.io/killer-snail/  
Privacy policy: https://imjaeseokk.github.io/killer-snail/privacy/

현실 세계 어딘가의 불멸 달팽이가 사용자를 계속 추적하는 Flutter 모바일 앱이다.
백그라운드 위치 추적 없이 저장 시각과 속도로 오프라인 이동을 복원한다.

현재 Android 개발 소스 버전은 `1.0.2+9`이다. 전체 개인정보처리방침을 앱에서 영어·한국어로
오프라인 열람할 수 있으며, 보상형 광고 전에 보상·취소·무작위 결과를 안내한다.
현재 빌드와 서명·기기·계정 검증 상태는 [PROJECT_STATUS.md](docs/PROJECT_STATUS.md)를 따른다.
[Google Play 등록 자료](docs/play/README.md)는 저장소의 `docs/play`에 포함한다.

## 구현된 기능

- 전경 위치 권한, 현재 위치 갱신, 거부·GPS 꺼짐·시간 초과 처리
- 3,000~6,000 km 거리의 최초 달팽이 생성
- 경과 시간 기반 이동 복원과 로컬 JSON 영속화
- 거리, ETA, 부재 중 이동량, 영문 지명 지도와 픽셀 아트 위치 마커
- 메인 화면의 작은 추적 지도와 탭해서 여는 전체 지도
- 보상형 광고 완료 후 Freeze, Knockback, Teleport 실행
- UMP 동의 확인 후 광고 초기화 및 Privacy options 재진입
- 분홍색 달팽이 자산, 이동 애니메이션, Freeze 시 정지·빙결 표시·카운트다운
- Android adaptive icon, Play 스토어 아이콘과 피처 그래픽

아직 포함하지 않은 후속 기능은 Local Notification과 별도 Game Over/재시작 화면이다.
iOS 광고는 테스트 ID 상태이며 Mac/Xcode에서 별도 검증해야 한다.

## 개발

    flutter pub get
    flutter analyze
    flutter test
    flutter run

릴리스 AAB:

    flutter build appbundle --release

Flutter SDK와 Android SDK를 설치하고 `flutter doctor`가 정상인지 확인한다. 이 앱은 Flutter
네이티브 프로젝트이므로 Expo Go에서는 실행할 수 없다.

## 문서

- [현재 프로젝트 상태](docs/PROJECT_STATUS.md)
- [변경 이력](CHANGELOG.md)
- [개발 로드맵](ROADMAP.md)
- [Play Console 업로드 순서](docs/PLAY_CONSOLE_UPLOAD.md)
- [Play 출시 준비 / 서명](docs/PLAY_RELEASE.md)
- [개인정보처리방침 초안](docs/PRIVACY_DRAFT.md)
- [실기기 검증](docs/DEVICE_TESTS.md)
- [Android 휴대폰 설치](docs/ANDROID_INSTALL.md)
- [인스타그램 게시 메모](docs/INSTAGRAM_CONTENT_GUIDE.md)

자동 테스트 통과와 실제 기기·Play 사전 출시 보고서 통과는 서로 다른 검증 단계다.
