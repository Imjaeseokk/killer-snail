# Changelog

이 프로젝트의 사용자 영향 변경 사항을 기록한다. 형식은 Keep a Changelog 관례를 따르고,
앱 버전은 Semantic Versioning과 Android `versionCode`를 함께 사용한다.

## [1.0.1+8] - 2026-12-30

### Fixed

- Android release 앱 시작 시 WorkManager의 Room 데이터베이스 구현이 제거되어 종료되던 문제 수정

### Changed

- Play Console 등록 패키지명 `com.jason.killersnail` 적용
- Android Gradle Plugin 9.1.1 적용 및 지도 타일 User-Agent 패키지명 갱신

## [1.0.0+5] - 2026-12-05

### Added

- 홈에서 언제든 열 수 있는 영어·한국어 전체 개인정보처리방침
- 광고 표시 전 WATCH AD와 CANCEL 선택, 보상과 무작위 Teleport 결과 안내
- 정책 접근·광고 취소·보상 미획득 회귀 테스트
- 저장소에서 찾을 수 있는 한국어·영어 Play 등록 문구와 그래픽

### Changed

- 지도 타일로 위치 관련 지역 정보가 전달되는 동작을 정책·요약·Data safety에 반영
- 로컬 저장 삭제와 제3자 데이터 삭제를 구분하고 기존 삭제 가능 답변 수정
- 광고 동의 변경 후 기존 광고를 비우고 요청 가능 여부를 다시 확인
- Android 최소 지원 버전을 API 24로 명시

## [1.0.2+9] - 2026-12-30

### Changed

- 지도 지명을 가능한 경우 영어로 표시하는 OpenFreeMap 벡터 지도로 변경
- 지도에서 달팽이와 사용자 위치를 카드 대신 픽셀 아트 마커로 표시
- 달팽이에서 사용자까지의 추적 경로를 점선으로 표시
- 지도 최소 줌을 2로 제한해 과도한 축소 방지
- 메인 화면에 달팽이와 사용자 위치가 보이는 작은 지도 추가; 탭하면 전체 지도 열기

## [Unreleased]

### Planned

- 거리 임계값 기반 Local Notification
- Game Over 및 Start Again 화면
- iOS 프로덕션 AdMob ID와 App Store 릴리스 검증

## [1.0.0+4] - 2026-10-21

### Added

- Android Play Console 업로드용 서명 AAB 및 upload certificate
- Google UMP 동의 갱신, 필요한 동의창 표시, 광고 요청 가능 여부 확인
- 필요한 지역에서 Privacy options를 다시 여는 앱 내 버튼
- 512×512 Play 스토어 아이콘과 1024×500 피처 그래픽
- 분홍색·눈 없는 달팽이 이미지와 부드러운 이동 애니메이션
- Freeze 상태의 애니메이션 정지, 빙결 색상, 눈 결정, 초 단위 카운트다운

### Changed

- `geolocator`를 14.1.2로 업데이트
- 광고 SDK 초기화를 UMP 확인 이후로 이동
- Android 릴리스에 인터넷 권한을 명시
- Freeze 활성 중 버튼을 `EXTEND FREEZE`로 표시

### Verified

- `flutter analyze` 오류 없음
- 자동 테스트 34개 통과
- release AAB bundletool 1.18.3 검증 통과
- AAB JAR 서명 및 생성 APK의 v2/v3 서명 검증 통과
- 생성 APK의 16 KB ZIP alignment 및 네이티브 ELF alignment 검증 통과

## [1.0.0+3] - 2026-09-23

### Added

- `candidate-v2-1-front` Android/iOS 런처 아이콘
- 보상형 광고 기반 Freeze, Knockback, Teleport
- 지도 화면, 달팽이와 사용자 마커, 자동 카메라 범위

### Changed

- 방어 기능의 시간 제한 제거
- Knockback을 현재 거리의 5~10%로 조정
- Teleport를 현재 거리의 50~150% 범위로 조정

## [1.0.0+1] - 2026-09-20

### Added

- 위치 권한과 현재 GPS 획득
- 달팽이 최초 생성, 경과 시간 이동, 거리와 ETA
- 로컬 저장과 앱 재실행 복원
- 핵심 시뮬레이션 및 영속성 테스트
