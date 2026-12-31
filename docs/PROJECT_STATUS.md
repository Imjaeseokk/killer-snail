# Immortal Snail 출시 준비 상태

확인일: 2026-12-31. 이 문서는 `codex/build8-map-preview-20261230` 작업 브랜치의 상태다.

## Google Play와 소스

- Google Play 프로덕션 앱: `com.jason.killersnail`, `1.0.1` (versionCode 8). 2026-12-24 전체 출시 확인.
- GitHub `main`: `1.0.1+8`, 같은 applicationId. 2026-12-30 커밋 `07e0f9d`에서 Android release 시작 문제를 수정.
- 이 작업 브랜치: `1.0.2+9`, 같은 applicationId. 지도 변경과 메인 화면 지도 미리보기를 적용했다.
- 사용자가 제공한 기존 업로드 키와 비공개 `key.properties`로 release AAB를 서명했다. 로컬 서명 인증서 SHA-256은 `F0:B3:66:EE:2A:B1:02:50:16:D6:A8:E6:78:B4:97:F2:1C:FA:7C:DD:15:7E:6D:E0:60:DD:52:0F:59:D1:2B:CB`이다. Play Console이 build9 AAB를 수락했으므로 업로드 키 재설정은 필요하지 않았다.
- Play Console 프로덕션에 build9 `1.0.2` AAB를 업로드하고 영어·한국어 출시 노트를 저장했다. 게시 개요에서 검토 제출을 확정했으며 `검토 중인 변경사항`으로 표시된다. 빠른 자동 검사 완료와 Google 심사가 남아 있다. 관리형 게시가 켜져 있어 승인 후 실제 게시에는 별도 작업이 필요하다.
- 기존 키가 없을 때 준비했던 새 키와 새 키로 서명한 AAB는 Play에 등록하거나 업로드하지 않았다.
- AdMob의 Play 연결 앱 `ca-app-pub-8730645550251210~4875275196`에 보상형 광고 단위 3개를 만들고 이 브랜치의 Android ID를 연결했다. AdMob 목록은 `준비됨`/`광고 게재 사용 설정됨`을 표시하며 `app-ads.txt`는 승인됨. 이전 앱 ID `~3714005911`의 단위는 build8에서 사용 중이므로 유지한다.

## 이번 변경

- 지도 지명을 가능한 경우 영어로 표시하는 OpenFreeMap 벡터 지도
- 달팽이와 사용자 위치를 카드 없이 픽셀 아트 마커로 표시
- 점선 추적 경로와 최소 줌 2
- 메인 화면에 작은 지도 미리보기 추가; 탭하면 전체 지도 열기

## 검증

| 항목 | 결과 |
|---|---|
| 정적 분석 | `flutter analyze` 문제 없음 |
| 자동 테스트 | 42개 통과 |
| Android 디버그 APK | 빌드 성공, package `com.jason.killersnail`, versionCode 9, versionName 1.0.2 |
| Release AAB | 기존 키로 생성 및 JAR 서명 검증, Play Console 업로드 수락 |
| 실제 기기·Play 내부 테스트 | 미검증 |

디버그 APK는 개발용 서명으로 생성됐으므로 Play 업데이트 파일이 아니다. release AAB의 병합 Manifest에서 package `com.jason.killersnail`, versionCode 9, versionName 1.0.2, Play 연결 AdMob 앱 ID를 확인했다. AAB 서명 인증서는 사용자가 제공한 기존 업로드 키와 일치하며 Play Console이 AAB를 수락했다. 지도와 광고, 위치 권한의 실제 Android 기기 검증은 남아 있다.

AdMob ID 변경 후 정적 분석과 42개 테스트를 다시 통과했다. 디버그 APK도 다시 빌드해 최종 AndroidManifest의 앱 ID `~4875275196`, package, versionCode 9를 확인했다. 디버그 빌드는 테스트 광고 단위를 사용하므로 새 운영 보상형 단위의 실제 게재 검증은 릴리스에서 해야 한다.

## 관련 파일

- [Play 업로드 절차](PLAY_CONSOLE_UPLOAD.md)
- [서명과 릴리스 검증](PLAY_RELEASE.md)
- [스토어 자료](play/README.md)
- [인스타그램 게시 메모](INSTAGRAM_CONTENT_GUIDE.md)
