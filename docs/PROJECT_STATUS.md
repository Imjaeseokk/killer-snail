# Immortal Snail 출시 준비 상태

코드 보완일: 2026-12-05. 최종 정리일: 2026-12-08.
Android 소스: `1.0.0+5`. 패키지: `com.immortalsnail.immortal_snail`.

## 결론

앱 내 정책·광고 고지와 제출 자료를 보완했고 설치용 Debug APK를 생성했다.
Google Play 프로덕션 출시 완료 상태는 아니다. 원래 업로드 키가 없어서 release AAB는
서명 단계에서 중단된다. Play·AdMob 계정 설정과 실제 기기 검증도 남아 있다.

## 이번 보완

- 홈의 `PRIVACY POLICY`에서 영어·한국어 전체 방침을 오프라인으로 열람
- 광고 표시 전 `WATCH AD`·`CANCEL` 선택과 보상·무작위 결과·취소 조건 안내
- 동의 변경 후 기존 광고·이전 요청 결과를 폐기하고 요청 가능 여부 재확인
- 지도 타일로 표시 지역이 전달되는 동작과 데이터 삭제 범위를 방침·Data safety에 반영
- Android minSdk 24 명시 및 AGP의 AAB 서명 경로에서도 설정 누락 오류를 명확히 표시
- `docs/play`에 한국어·영어 스토어 문구와 아이콘·피처 그래픽 포함

## 검증 결과

| 항목 | 결과 |
|---|---|
| 도구 | Flutter 3.47.3, Dart 3.13.3, JDK 21, Android API 36와 NDK 28.2 |
| 의존성 잠금 | `flutter pub get --enforce-lockfile` 성공 |
| 정적 분석 | 문제 없음 |
| 회귀 테스트 | 39개 통과, 기존 34개와 새 정책·광고·동의 테스트 5개 |
| 시각 확인 | 합성 상태의 Flutter 위젯 캡처 3장 생성·검토. Android 실기기 화면 캡처와 구분 |
| 설치용 APK | Debug 빌드 성공, Android Debug 인증서 서명 검증 |
| APK 정보 | versionCode 5, versionName 1.0.0, minSdk 24, targetSdk 36 |
| Android 광고 의존성 | Google Mobile Ads 25.4.0, UMP 4.0.0 |
| Release AAB | `:app:signReleaseBundle`에서 원래 `android/key.properties` 부재로 중단 |
| 실기기·광고 운영 | 미검증 |

39개 회귀 테스트와 빌드 로그는 2026-12-05의 실행 결과다. 이전 build4의 AAB·서명·16 KB
검증 기록을 새 build5의 검증 결과로 사용하지 않는다. SDK 설치 부족은 해결했다.

API 36 에뮬레이터는 KVM 장치에 접근할 수 없었고 소프트웨어 부팅에서도 Android package
서비스가 준비되지 않아 앱 설치를 완료하지 못했다. 해당 검토용 에뮬레이터는 종료했다.
위젯 렌더 이미지는 합성 GPS와 가짜 광고 서비스를 사용하므로 스토어용 실기기 스크린샷으로
제출하지 않는다.

병합 APK에는 광고 ID·AdServices 권한과 라이브러리의 `FOREGROUND_SERVICE` 권한,
Geolocator의 location 유형 서비스 선언이 포함된다. 앱은 단일 위치 요청을 사용하며
foreground notification 설정이나 위치 스트림을 실행하지 않는다. Manifest에 서비스가
없다고 선언하지 않고, 최종 release Manifest와 Console의 서비스 질문을 함께 확인한다.

## 파일과 업로드 위치

- 저장소 등록 자료: `docs/play/README.md`
- 정책 사이트 소스: `site/privacy/index.html`
- 앱 정책 본문: `assets/legal/privacy_policy_en.txt`, `privacy_policy_ko.txt`
- 로컬 설치용 APK: `build/app/outputs/flutter-apk/app-debug.apk`
- 빌드·검증 증빙과 자료 묶음: 이 작업의 `output` 폴더
- 도메인 루트 app-ads.txt 변경안: [웹사이트 PR 4](https://github.com/Imjaeseokk/Imjaeseokk.github.io/pull/4)

변경은 별도 브랜치와 검토용 PR로 전달한다. PR 업로드는 기본 브랜치 병합·사이트 배포나
Play Console 업로드가 아니다. 공개 URL이 최신 정책으로 바뀌었는지는 배포 후 확인한다.

## 남은 작업

1. 원래 업로드 키와 인증서, Play의 현재 최고 versionCode를 확인한다. 새 키를 임의 대체하지 않는다.
2. 원래 키로 release AAB를 빌드하고 bundletool·인증서·생성 APK 정렬·16 KB 기기 호환을 검증한다.
3. 내부 테스트와 실제 기기에서 GPS·지도·UMP·보상·저장 복원을 확인하고 실제 화면을 캡처한다.
4. PR 검토·병합 후 공개 정책과 도메인 루트 app-ads.txt 응답, AdMob 실제 크롤러 검증을 확인한다.
5. Play 신원·기기 인증, 국가·가격·연령·IARC·광고·Data safety를 운영자가 저장한다.
6. 해당 신규 개인 계정은 최소 12명 연속 14일 비공개 테스트와 프로덕션 권한 신청을 완료한다.

후속 제품 기능인 Local Notification, 별도 Game Over·재시작 화면과 iOS 출시 검증은 포함하지 않았다.
