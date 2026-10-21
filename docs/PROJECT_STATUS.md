# Immortal Snail 프로젝트 상태

기준일: 2026-10-21  
현재 버전: `1.0.0+4`  
Android 패키지: `com.immortalsnail.immortal_snail`

## 현재 결론

Android 앱 코드는 Play 내부 테스트에 올릴 수 있는 출시 후보 상태다. 서명된 Android App
Bundle(AAB)을 생성하고 정적 분석, 자동 테스트, Bundle 검증, 서명과 16 KB 정렬을 확인했다.

운영자명·지원 이메일을 반영한 개인정보처리방침과 프로젝트 소개 페이지는 로컬에 준비했다.
아직 GitHub 공개/Pages 배포, 앱 내부 정책 접근, AdMob app-ads.txt 도메인 루트 인증, 최신
실기기 스크린샷, Play Console 설문 저장 및 내부 테스트는 완료되지 않았다.

## 구현 완료

- 전경 위치 권한과 단일 현재 위치 획득
- 위치 거부, 영구 거부, GPS 비활성, 시간 초과, 설정 이동 처리
- 최초 위치에서 3,000~6,000 km 떨어진 달팽이 생성
- Haversine 기반 거리와 지구 표면 이동
- 저장 시각 기반 오프라인 이동 복원
- 파일 기반 원자적 로컬 저장과 손상·저장 실패 보호
- 거리, ETA, 부재 시간과 이동량 표시
- OpenStreetMap 지도와 사용자·달팽이 마커
- 보상형 광고 완료 후 Freeze 10분, Knockback 5~10%, Teleport 50~150%
- Android 프로덕션 AdMob App ID와 광고 단위, 디버그 테스트 광고 분리
- UMP 동의 확인 후 광고 SDK 초기화와 Privacy options 진입점
- 분홍색·눈 없는 달팽이, 이동 애니메이션, Freeze 시 정지·빙결·카운트다운
- Android/iOS 런처 아이콘과 Android adaptive icon
- foreground 위치만 사용하고 background location 권한은 사용하지 않음

## 자동 검증 결과

| 항목 | 결과 |
|---|---|
| `flutter analyze` | 문제 없음 |
| `flutter test` | 34개 통과 |
| release AAB 빌드 | 성공 |
| bundletool 1.18.3 validate | 통과 |
| AAB 서명 | JAR 서명 확인 |
| 생성 universal APK | v2/v3 서명 확인 |
| 16 KB ZIP alignment | 통과 |
| 네이티브 ELF LOAD alignment | 모두 0x4000 이상 |
| target/min SDK | 36 / 24 |
| AAB ABI | arm64-v8a, armeabi-v7a, x86_64 |

실제 Android 기기가 현재 연결되어 있지 않아 release 빌드의 GPS, UMP 동의창, 실제 보상형
광고와 지도 타일은 이번 검증에서 실행하지 못했다. Play 내부 테스트와 사전 출시 보고서에서
반드시 확인한다.

## Play 전달물

서명된 AAB와 스토어 그래픽은 로컬 `release/play` 폴더와 별도 전달 ZIP에 보관한다. 모바일
앱 패키지와 signing 자료는 공개 소스 저장소에 포함하지 않는다.

- `release/play/ImmortalSnail-1.0.0-build4.aab`
- `release/play/store-icon-512.png`
- `release/play/feature-graphic-1024x500.png`
- `release/play/upload_certificate.pem`
- `release/play/app-ads.txt`
- `release/play/store-listing-ko.md`
- `release/play/store-listing-en.md`
- `release/play/privacy-policy/index.html`
- `release/play/CONTACT_VALUES_REQUIRED.md`
- `release/play/README_UPLOAD.md`

Play Console 입력 자료:

- `docs/PLAY_CONSOLE_DECLARATIONS.md`: 전체 항목별 제출 답변
- `docs/DATA_SAFETY_DECLARATION.md`: 데이터 유형·목적별 Data safety 답변
- `docs/CONTENT_RATING_ANSWERS.md`: IARC 콘텐츠 등급 설문
- `docs/PRIVACY_POLICY_KO.md`: 공개용 개인정보처리방침 원고

업로드 키와 암호는 저장소 밖의 안전한 로컬 경로에 보관한다. keystore와 credentials 파일은
함께 암호화 백업하고, 저장소나 공개 파일 공유에 올리지 않는다.

## 외부 완료 필요 항목

1. 실제 운영자명, 지원 이메일, 시행일을 넣은 개인정보처리방침을 공개 HTTPS URL에 게시한다.
2. 앱 안 Privacy policy 링크를 해당 URL에 연결한다.
3. AdMob `Privacy & messaging`에서 필요한 메시지를 작성·게시한다.
4. 개발자 웹사이트 루트에 제공된 `app-ads.txt`를 게시하고 AdMob에서 검증한다.
5. 최신 release 빌드의 실제 화면 스크린샷을 최소 2장 캡처한다.
6. Play Console의 광고, 대상 연령, 콘텐츠 등급, Data safety 설문을 실제 운영 기준으로 답한다.
7. 내부 테스트 후 필요 시 12명/14일 비공개 테스트를 진행한다.

## 문서 운영 방식

- `README.md`: 신규 개발자가 프로젝트를 시작할 때 보는 개요와 실행법
- `CHANGELOG.md`: 이미 들어간 버전별 사용자 영향 변경 사항
- `ROADMAP.md`: 앞으로 할 일과 단계별 완료 여부
- `docs/PROJECT_STATUS.md`: 현재 출시 가능 상태, 검증 결과, 차단 요소의 단일 스냅샷
- `docs/PLAY_CONSOLE_UPLOAD.md`: 반복 가능한 배포 절차
- `docs/PLAY_CONSOLE_DECLARATIONS.md`: Play Console 제출 선택값의 기준 문서

일반 개발팀에서는 이 조합을 많이 사용한다. 단순 `PROGRESS.md` 하나만 계속 늘리는 것보다
완료 이력, 현재 상태, 미래 계획을 분리하면 문서가 오래되어도 의미가 섞이지 않는다.
