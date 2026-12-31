# Android 릴리스 준비와 서명

코드 버전 `1.0.2+9`, applicationId `com.jason.killersnail`.
compileSdk와 targetSdk는 36, minSdk는 24다. 최신 실행 결과는 [프로젝트 상태](PROJECT_STATUS.md)를 따른다.

## 원래 업로드 키 연결

`android/key.properties.example`을 참고해 `android/key.properties`를 로컬에서 준비한다.
원래 keystore의 안전한 경로, alias, 비밀번호를 연결한다. 키·비밀번호를 Git, PR 본문,
공개 자료나 채팅에 붙여 넣지 않는다. 기존 Play 앱의 업로드 인증서 지문과 비교한다.
기존 키를 처음에는 찾지 못해 2026-12-31에 앱 전용 새 업로드 키와 서명 AAB를
저장소 밖에 준비했다. 이후 사용자가 `~/.config/immortal-snail/upload-keystore.jks`를
제공했다. 비밀번호와 Play 업로드 인증서 일치 여부를 확인한 후 기존 키라면 그 키로
다시 빌드한다. 준비했던 새 키는 Play에 등록되지 않았으므로 새 키로 서명한 AAB는
업로드하지 않는다. 기존 키가 맞지 않거나 사용할 수 없는 경우에만 업로드 키 재설정을 검토한다.

## 검증과 빌드

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter build apk --debug
flutter build appbundle --release
```

Debug APK는 개발·설치 검증용이며 Google 테스트 광고를 요청한다. Play에 제출할 파일은
Play에 현재 등록된 업로드 키, 또는 재설정 승인 후 새 키로 서명한 release AAB다.
실제 광고로 개발 테스트하지 않는다.
서명 설정이 없으면 release 빌드가 명확히 실패하며 debug 키로 대체하지 않는다.

AAB의 bundletool 유효성, JAR 서명과 인증서, 최종 병합 Manifest의 권한, 생성 APK의
ZIP·ELF 정렬과 16 KB 페이지 크기 기기 호환을 확인한다. 단순 Dart 테스트 통과가 이 검증을
대신하지 않는다. 이전 build4 및 Play build8의 검증 기록은 새 build9의 결과가 아니다.

## 등록 자료와 운영 설정

[docs/play](play/README.md)에 등록 문구와 그래픽이 있다. 앱 내부 전체 방침·광고 사전
선택은 구현됐지만 공개 정책 배포, AdMob UMP 메시지·앱 연결·광고 등급·도메인 루트
app-ads.txt 검증, Play 계정·국가·연령·IARC·Data safety 저장은 별도 확인 대상이다.
지도 타일로 표시 지역이 외부에서 처리되므로 위치가 전혀 기기 밖으로 나가지 않는다고
선언하지 않는다. [업로드 절차](PLAY_CONSOLE_UPLOAD.md)를 따른다.

iOS 프로덕션 광고 ID와 Mac/Xcode의 빌드·실기기 검증은 Android 준비와 별개다.
