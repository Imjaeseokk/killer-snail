# Google Play 출시 준비
확인일: 2026-10-21. Android `1.0.0+4` 출시 후보 AAB를 생성했으며 프로덕션 제출 전
실기기·스토어·정책 검수가 필요하다. 실제 업로드 순서는 `PLAY_CONSOLE_UPLOAD.md`를 따른다.

## 반영한 설정
- Android compileSdk / targetSdk 36. API 36 플랫폼을 설치해야 한다.
- 전경 coarse/fine 위치 권한만 사용. 백그라운드 위치 및 foreground service 없음.
- 권한 설명, 거부·영구 거부·GPS 꺼짐·시간 초과·재시도·설정 복귀 처리.
- 마지막 위치와 게임 상태를 로컬 JSON으로 저장. 자체 서버 전송/분석 SDK 없음.
- Android 백업 비활성화 및 클라우드/기기 전송 제외 규칙 적용.
- UMP 동의 상태 확인 후에만 광고 SDK와 보상형 광고를 초기화.
- 릴리스는 별도 upload key로 서명. debug 키 대체 서명 제거.
- key.properties/keystore Git 제외. 키와 비밀번호는 직접 안전한 장소에 보관.

## 계정 소유자가 준비할 것
- Play Console 계정 및 개발자 신원/연락처 인증. 신규 계정은 일회성 US$25.
- 개인 계정은 콘솔의 Android 기기 인증 요청 확인.
- 2023-11-13 이후 생성된 개인 계정은 최소 12명이 연속 14일 참여하는
  비공개 테스트 후 프로덕션 액세스 신청. 테스트 피드백과 수정 내역 기록.
- 개발자 표시 이름(`Jaeseokk`)과 지원 이메일(`kakaokokoa9971@gmail.com`) 확정.
  배포 국가와 대상 연령층은 Play Console에서 계정 소유자가 선택해야 한다.
- 현재 applicationId: com.immortalsnail.immortal_snail.
  첫 업로드 전에 최종 소유 식별자로 확정. 업로드 후 패키지명 변경은 별도 앱이다.
- 실제 연락처를 넣은 개인정보처리방침 원고와 페이지는 준비됨. 공개 HTTPS 배포 후
  앱 안에서도 정책을 열 수 있게 연결하고 실제 기기에서 확인할 것.

## 릴리스 빌드
1. Android Studio / SDK command-line tools, API 36, build-tools, JDK 17 이상을 준비.
2. flutter doctor -v, flutter doctor --android-licenses 실행 및 라이선스 직접 확인.
3. 외부 안전 경로에서 upload keystore 생성:
   keytool -genkeypair -v -keystore <secure-local-path>/immortal-snail-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
4. android/key.properties.example을 android/key.properties로 복사하고 로컬 값 입력.
   Windows 경로는 C:/... 형식을 사용. 비밀번호를 명령줄/커밋/채팅에 넣지 않는다.
5. flutter analyze / flutter test / flutter build appbundle --release 실행.
6. build/app/outputs/bundle/release/app-release.aab를 내부 테스트 트랙에 업로드.
7. Play App Signing 설정. upload 키는 앱 서명 키와 구별해 보관.
8. 실제 서명 AAB의 target SDK, 권한, 64-bit ABI, 16 KB 페이지 크기 호환성 검사.
   Flutter 사용만으로 호환성이 검증된 것은 아니다. Play 사전 출시 보고서와
   16 KB 에뮬레이터에서 실행 확인. 새 네이티브 SDK 추가 때마다 다시 검사.
9. 업데이트마다 pubspec.yaml의 +build number 증가.

## 스토어 등록 자료 / 콘솔 선언
- 이름 30자, 짧은 설명 80자, 상세 설명 4,000자 이내.
- 스토어 아이콘 512×512 PNG와 피처 그래픽 1024×500은 `release/play`에 준비됨.
  최신 release 앱을 실제 휴대폰에서 캡처한 화면 최소 2장은 별도로 준비할 것.
- 앱 카테고리, 연락처, 콘텐츠 등급 설문, 대상 사용자/연령, 광고 포함 여부,
  앱 액세스(현재 계정/로그인 없음), Data safety, 개인정보처리방침 URL.
- 현재 앱 코드의 위치는 기기 밖으로 전송되지 않는다. Data safety의 수집은
  기기 밖 전송 기준이므로 최종 바이너리와 모든 SDK를 감사해 답변한다.
- OpenStreetMap 타일과 AdMob SDK의 데이터 처리를 반영해 Data safety·처리방침·광고 선언,
  지역별 동의/UMP 흐름을 출시 전에 완료한다.
- Android AdMob App ID와 세 Rewarded 광고 단위를 적용했다. 디버그/프로필은 Google 테스트
  광고 단위를 사용하고, 릴리스 빌드만 실제 Android 광고 단위를 사용한다.

## 제출 전 미완료 항목

지도·방어·자동 테스트·최종 아이콘·UMP·서명 AAB는 완료했다.
외부 완료가 필요한 항목은 개인정보처리방침 공개/앱 내 접근, AdMob 메시지와
app-ads.txt 검증, 실제 휴대폰 스크린샷, Play Console 정책 설문, 내부 테스트와 사전 출시
보고서다. Game Over와 Local Notification은 현재 출시 후보 범위 밖의 후속 기능이다.

릴리스 AAB는 minSdk 24, targetSdk 36, arm64-v8a/armeabi-v7a/x86_64를 포함한다.
bundletool 검증, 서명 검증, 16 KB ZIP/ELF 정렬 검증을 통과했다.
iOS는 Windows에서 검증 불가. Mac에서 위치 권한과 geolocator_apple 설정 검증.
Swift Package Manager 사용 시 Always-permission bypass 매크로의 플러그인 빌드 적용 여부를
확인할 것(현재 SPM 패키지 기본값에는 매크로가 없음). 불필요한 Always 권한을 추가하지 않는다.

## 공식 자료
- 계정: https://support.google.com/googleplay/android-developer/answer/6112435
- 테스트: https://support.google.com/googleplay/android-developer/answer/14151465
- API 36: https://developer.android.com/google/play/requirements/target-sdk
- 16 KB: https://developer.android.com/guide/practices/page-sizes
- 사용자 데이터: https://support.google.com/googleplay/android-developer/answer/10144311
- Data safety: https://support.google.com/googleplay/android-developer/answer/10787469
- 스토어 자료: https://support.google.com/googleplay/android-developer/answer/9866151
- 릴리스: https://support.google.com/googleplay/android-developer/answer/9859348
- Flutter 서명: https://docs.flutter.dev/deployment/android
- 위치: https://pub.dev/packages/geolocator
