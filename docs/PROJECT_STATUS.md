# Immortal Snail 출시 준비 상태

확인일: 2026-12-30. 이 문서는 `codex/build8-map-preview-20261230` 작업 브랜치의 상태다.

## Google Play와 소스

- Google Play 프로덕션 앱: `com.jason.killersnail`, `1.0.1` (versionCode 8). 2026-12-24 전체 출시 확인.
- GitHub `main`: `1.0.1+8`, 같은 applicationId. 2026-12-30 커밋 `07e0f9d`에서 Android release 시작 문제를 수정.
- 이 작업 브랜치: `1.0.2+9`, 같은 applicationId. 지도 변경과 메인 화면 지도 미리보기를 적용했으며 Play에는 아직 업로드하지 않았다.
- Play Console에는 지도 업데이트 출시 노트만 임시저장됐다. AAB 제출·심사·출시는 완료되지 않았다.
- 2026-12-31에 새 업로드 키를 저장소 밖에 준비하고 build9 release AAB를 생성했다. 이 키는 Play의 현재 업로드 키와 아직 교체되지 않았다. 현재 AAB를 Console에 올리기 전에 계정에서 업로드 키 재설정 요청과 승인이 필요하다.
- 이후 사용자가 `~/.config/immortal-snail/upload-keystore.jks`를 제공했다. JKS 공개 인증서와 alias `upload`를 확인했지만 비밀번호와 Play 업로드 인증서 일치 여부는 아직 확인하지 못했다. 기존 키로 확인되면 새 키 재설정 없이 해당 키로 다시 빌드한다. 새 키의 서명 설정은 활성 빌드 설정에서 분리했다.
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
| Release AAB | 생성 및 JAR 서명 검증. 새 키로 서명했으나 Play 업로드 키 재설정 전이므로 제출 불가 |
| 실제 기기·Play 내부 테스트 | 미검증 |

디버그 APK는 개발용 서명으로 생성됐으므로 Play 업데이트 파일이 아니다. 새 release AAB의 병합 Manifest에서 package `com.jason.killersnail`, versionCode 9, versionName 1.0.2, Play 연결 AdMob 앱 ID를 확인했다. AAB 서명 인증서는 로컬 새 업로드 키 인증서와 일치한다. Play에 제출하기 전에 업로드 키 재설정을 승인받고 AAB·생성 APK의 16 KB 호환을 추가 검증해야 한다. 지도와 광고, 위치 권한은 실제 Android 기기와 Play 내부 테스트에서 확인해야 한다.

AdMob ID 변경 후 정적 분석과 42개 테스트를 다시 통과했다. 디버그 APK도 다시 빌드해 최종 AndroidManifest의 앱 ID `~4875275196`, package, versionCode 9를 확인했다. 디버그 빌드는 테스트 광고 단위를 사용하므로 새 운영 보상형 단위의 실제 게재 검증은 릴리스에서 해야 한다.

## 관련 파일

- [Play 업로드 절차](PLAY_CONSOLE_UPLOAD.md)
- [서명과 릴리스 검증](PLAY_RELEASE.md)
- [스토어 자료](play/README.md)
- [인스타그램 게시 메모](INSTAGRAM_CONTENT_GUIDE.md)
