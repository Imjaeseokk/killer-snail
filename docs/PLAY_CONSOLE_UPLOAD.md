# Google Play Console 업로드 절차

기준 빌드: Immortal Snail `1.0.0+4`  
패키지명: `com.immortalsnail.immortal_snail`

## 1. 업로드 전 계정 작업

1. Play Console에서 **앱 만들기**를 선택한다.
2. 기본 언어와 앱 이름 `Immortal Snail`을 입력한다.
3. 현재 제품 성격에는 **게임 / 캐주얼**, **무료**가 적합하다. 최종 분류는 운영자가 확정한다.
4. 지원 이메일을 입력하고 정책·수출법·Play App Signing 약관을 확인한다.
5. 패키지명은 첫 AAB 업로드 뒤 바꿀 수 없으므로 위 패키지명을 최종 확인한다.

## 2. 첫 내부 테스트 릴리스

1. `테스트 및 출시 → 테스트 → 내부 테스트`로 이동한다.
2. 새 릴리스를 만들고 Play App Signing을 사용한다.
3. 아래 AAB를 업로드한다.

       release/play/ImmortalSnail-1.0.0-build4.aab

4. 출시 노트 예시:

       Initial internal test release.
       Location-based snail pursuit, offline movement restoration,
       map view and rewarded defense actions.

5. 본인 Google 계정을 내부 테스터로 추가하고 참여 링크에서 설치한다.
6. 위치 권한, 앱 재실행 복원, 지도, UMP 동의창, 세 보상형 광고와 Freeze 카운트다운을 확인한다.

이 AAB는 upload key로 서명돼 있다. Play는 Play App Signing의 앱 서명 키로 사용자 설치 APK를
다시 서명한다. `release/play/upload_certificate.pem`은 공개 인증서이며, keystore와 비밀번호는
저장소 밖에 보관한다.

## 3. 앱 콘텐츠와 정책 입력

각 화면의 권장 선택값은 `docs/PLAY_CONSOLE_DECLARATIONS.md`, 데이터 유형별 입력은
`docs/DATA_SAFETY_DECLARATION.md`, 등급 설문은 `docs/CONTENT_RATING_ANSWERS.md`를 사용한다.

- 개인정보처리방침: 공개 HTTPS URL 필요. PDF나 편집 가능한 문서 링크는 사용하지 않는다.
- 광고: **광고 포함**으로 선언한다.
- 앱 액세스: 로그인이나 제한된 계정이 없으므로 특별한 액세스 요구 없음.
- 위치: foreground coarse/fine만 사용. background location은 사용하지 않는다.
- 대상 연령: 달팽이 밈과 광고가 있는 게임이라는 실제 운영 방침에 맞춰 확정한다.
- 콘텐츠 등급: 폭력 표현은 없지만 `살인달팽이`의 위협적 문구를 설문에 사실대로 반영한다.
- Data safety: GPS 좌표는 앱 전용 로컬 파일에만 저장되고 자체 서버로 전송하지 않는다.
  다만 Google Mobile Ads SDK와 OpenStreetMap 요청의 네트워크·기기 데이터 처리는 최종 SDK와
  Play SDK Index 안내를 기준으로 선언한다.
- 데이터 삭제: 계정이 없으며 앱 데이터 삭제 또는 앱 제거로 로컬 저장을 삭제할 수 있음을 설명한다.

## 4. 스토어 등록정보

- 텍스트 초안: `release/play/store-listing-ko.md`
- 앱 아이콘: `release/play/store-icon-512.png`
- 피처 그래픽: `release/play/feature-graphic-1024x500.png`
- 휴대전화 스크린샷: 최신 release 앱을 실제 기기에서 캡처한 PNG/JPEG 최소 2장
- 권장 스크린샷: 1080×1920 세로 4장
  1. 홈 거리·ETA
  2. 지도에서 YOU/SNAIL
  3. Freeze 상태와 카운트다운
  4. Rewarded defense 버튼

상태바에는 개인 알림이나 통신사 개인정보가 보이지 않게 한다. 스크린샷은 현재 버전의 실제 UI를
보여야 하며 광고 성과, 순위, 과장된 기능을 넣지 않는다.

## 5. AdMob 출시 설정

1. AdMob 앱 상태가 `Ready`인지 확인한다.
2. `Privacy & messaging`에서 GDPR 등 필요한 메시지를 게시한다.
3. `app-ads.txt`를 개발자 웹사이트 도메인의 루트에 게시한다. 현재 프로젝트 GitHub Pages는
   하위 경로(`/killer-snail/`)에 있으므로 이 저장소에 포함한 파일만으로는 루트 경로 인증이
   되지 않을 수 있다. 기존 개인 사이트는 변경하지 않기로 했으므로 AdMob 인증은 보류 상태다.
4. Play 스토어 등록정보의 개발자 웹사이트에 같은 도메인을 입력한다.
5. AdMob에서 app-ads.txt가 `Verified`인지 확인한다.

디버그 빌드는 Google 테스트 광고 ID를 사용한다. 이 release AAB만 Android 실제 광고 단위를
사용한다. 개발자가 자신의 실제 광고를 반복해서 누르지 않는다.

## 6. 프로덕션 전 검증

1. Play 사전 출시 보고서의 충돌, ANR, 접근성, 보안 경고를 확인한다.
2. Android 7 이상과 최신 Android 실제 기기에서 테스트한다.
3. 개인 개발자 계정이 2023-11-13 이후 생성됐다면 Play Console 안내에 따라 최소 12명이
   연속 14일 참여하는 비공개 테스트를 완료하고 프로덕션 액세스를 신청한다.
4. 다음 업로드부터 `pubspec.yaml`의 `+versionCode`를 반드시 증가시킨다.

## 7. 아직 Play Console에서 완료할 항목

- 개인정보처리방침 앱 내부 링크가 포함된 새 빌드
- 확정한 지원 이메일, 웹사이트, 개인정보처리방침 URL 저장
- 배포 국가와 대상 연령
- 무료 앱 확정 및 최종 카테고리
- 앱 콘텐츠 선언 11개 항목 저장 및 검토 상태 확인

확정한 연락처와 URL은 `docs/PLAY_CONSOLE_DECLARATIONS.md`에 있다. GitHub Pages에 공개할
개인정보처리방침은 `site/privacy/index.html`이다. Play 전달물의 HTML 복사본은 로컬 전용
`release/play/privacy-policy/index.html`에 보관한다.
