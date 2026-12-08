# Google Play Console 제출 답변표

기준 빌드: Immortal Snail `1.0.0+5`
패키지명: `com.immortalsnail.immortal_snail`
작성 기준일: 2026-12-05

이 문서는 현재 소스와 포함 SDK를 기준으로 작성한 제출용 체크리스트다. Play Console의 문구와
선택지 배열은 계정/지역에 따라 조금 다를 수 있으므로, 같은 의미의 선택지를 고른다.

## 제출 전 반드시 채울 값

- 개발자 또는 사업자 표시명: `Jaeseokk` (GitHub 표시명)
- 지원 이메일: `kakaokokoa9971@gmail.com`
- 개인정보 문의 이메일: `kakaokokoa9971@gmail.com`
- 개발자 웹사이트: `https://imjaeseokk.github.io/killer-snail/`
- 개인정보처리방침: `https://imjaeseokk.github.io/killer-snail/privacy/`
- 개인정보처리방침 시행일: `2026-12-05`

개인정보처리방침 URL은 로그인, 지역 제한, 다운로드가 없어야 하고 PDF나 수정 가능한 공유 문서가
아니어야 한다. 공개용 정적 페이지는 `site/privacy/index.html`이다.

## 앱 콘텐츠

### 개인정보처리방침

- 선택: 공개한 개인정보처리방침 HTTPS URL 입력
- 원고: `docs/PRIVACY_POLICY_KO.md`
- 게시 파일: `site/privacy/index.html`
- 확인: 앱 이름, 운영자명, 이메일, 시행일을 실제 값으로 치환
- 확인: 홈의 `PRIVACY POLICY`에서 영어·한국어 전체 정책을 오프라인으로 읽을 수 있음.
- 이번 브랜치의 `site/privacy/index.html`을 공개 사이트에 반영한 뒤 앱 본문과 일치하는지 확인. 소스 수정만으로 사이트가 게시됐다고 가정하지 않음.

### 병합된 권한과 서비스

Debug APK에서 광고 ID·AdServices, `FOREGROUND_SERVICE` 권한과 Geolocator의 location 유형
서비스 선언을 확인했다. 앱은 단일 전경 위치 요청을 사용하고 위치 스트림이나 foreground
notification 설정을 사용하지 않는다. 라이브러리 선언과 앱의 실제 서비스 실행을 구분하며,
최종 release Manifest 및 Console에 나타나는 foreground service 질문을 확인한다.

### 로그인 세부정보 / 앱 액세스

- 선택: **앱의 모든 기능을 로그인 자격 증명이나 특별 액세스 없이 이용할 수 있음**
- 검토자용 계정: 없음
- 추가 안내가 필요하면 다음 문구 사용:

> No account or sign-in is required. Grant foreground location permission when prompted. The map and rewarded ads require an internet connection. All game screens can be accessed without membership, payment, or a special geographic location.

위치 권한 요청은 로그인이나 제한된 콘텐츠가 아니다. 다만 검토자가 위치 권한을 거부하면 최초
게임 생성이 제한되므로 위 문구를 검토 메모에 넣는다.

### 광고

- 선택: **예, 앱에 광고가 포함되어 있습니다**
- 형식: Google AdMob 보상형 광고
- 노출 방식: 사용자가 Freeze, Knockback, Teleport를 누른 뒤 광고 시청을 명시적으로 선택
- 배너/전면 강제 광고: 없음
- 보상 지급 조건: 보상을 획득한 경우에만 방어 동작 실행
- 권장 AdMob 차단 설정: 최대 광고 콘텐츠 등급 `T` 이하

### 콘텐츠 등급

- 설문 이메일: `kakaokokoa9971@gmail.com`
- 유형: 게임
- 인앱 구매: 없음
- 광고: 있음
- 사용자 생성 콘텐츠/사용자 간 소통: 없음
- 위치 공유: 없음. 위치를 다른 사용자에게 공개하지 않음
- 폭력: 묘사 없음. 피, 상처, 공격 장면, 무기 없음
- 공포/위협: **경미한 공포 또는 긴장감 있음**으로 답변
  - 불멸의 달팽이가 사용자를 추적한다는 설정
  - `THE SNAIL IS COMING`, `IT FOUND YOU` 같은 문구
- 성적 콘텐츠/노출, 욕설, 약물, 도박: 없음
- 무제한 웹 액세스: 없음

정확한 화면별 답변은 `docs/CONTENT_RATING_ANSWERS.md`를 따른다. 최종 등급은 IARC가 결정하며,
예상 등급을 임의로 스토어 문구에 표기하지 않는다.

### 타겟층 및 콘텐츠

- 권장 연령대: **16~17세**, **18세 이상**
- 아동 대상 앱: 아니요
- 아동에게 특별히 어필하도록 설계됨: 아니요
- 가족용 프로그램 참여: 아니요

달팽이 캐릭터가 있다는 이유만으로 아동 연령대를 선택하지 않는다. 위치와 보상형 광고를 사용하는
다크 유머 게임이며 현재 설계는 16세 이상을 대상으로 한다. 15세 이하까지 확대하려면 해당 국가의
아동 기준, Families 정책, 광고 연령 처리와 소재를 다시 검토해야 한다.

### 데이터 보안

`docs/DATA_SAFETY_DECLARATION.md`의 표를 그대로 사용한다. 핵심 답변은 다음과 같다.

- 앱이 사용자 데이터를 수집하거나 공유하는가: **예**
- 전송 중 암호화: **예**
- 계정 생성 지원: **아니요**
- 정밀 위치: 기기 안에서만 사용하므로 Play 정의상 수집/공유하지 않음
- 신고 데이터: 대략적 위치, 앱 상호작용, 진단정보, 기기 또는 기타 ID
- 사유: 광고/마케팅, 분석, 사기 방지·보안·규정 준수

### 정부 앱

- 선택: **아니요, 정부 기관이 개발하거나 정부 기관을 대신해 개발한 앱이 아닙니다**
- 정부 정보 제공: 없음

### 금융 기능

- 선택: **내 앱은 금융 기능을 제공하지 않습니다**
- 결제, 대출, 금융 조언, 투자, 가상자산, 지갑, 송금, 포인트 거래 기능: 없음
- 광고 시청 보상은 앱 안의 일시적 게임 동작이며 금융 보상이나 현금성 포인트가 아님

### 건강

- 선택: **내 앱은 건강 기능을 제공하지 않습니다**
- 건강 데이터 접근: 없음
- 위치 사용은 게임 거리 계산 목적이며 운동/건강 추적 목적이 아님

## 앱이 분류 및 표시되는 방식

### 앱 카테고리 및 태그

- 앱 또는 게임: **게임**
- 카테고리: **캐주얼**
- 가격: **무료**
- 추천 태그: `Casual`, `Simulation` 중 콘솔에서 실제 제공되는 관련 태그만 선택

### 연락처 세부정보

- 이메일: `kakaokokoa9971@gmail.com` — 필수이며 스토어에 공개됨
- 웹사이트: `https://imjaeseokk.github.io/killer-snail/`
- 전화번호: 선택 사항. 공개 가능한 지원 번호가 있을 때만 입력

지원 이메일은 실제 수신 가능한 주소를 사용하고 스팸함도 확인한다.

### 기본 스토어 등록정보

- 기본 언어 권장: 한국어(대한민국)
- 앱 이름: `Immortal Snail`
- 한국어 텍스트: `docs/play/store/ko-KR/full-description.txt`
- 영어 텍스트: `docs/play/store/en-US/full-description.txt`
- 앱 아이콘: `docs/play/graphics/store-icon-512.png`
- 피처 그래픽: `docs/play/graphics/feature-graphic-ko-1024x500.png`
- 휴대전화 스크린샷: 실제 release 앱 화면 최소 2장 필요
- 권장 캡처: 홈, 지도, Freeze 활성 상태, 보상형 방어 버튼

스크린샷에는 개인 알림, 이메일, 통신사 정보 등 불필요한 개인정보를 노출하지 않는다.

## 권장 입력 순서

1. Play Console 연락처와 웹사이트를 입력한다.
2. HTML 개인정보처리방침을 공개 HTTPS URL에 게시한다.
3. 앱 콘텐츠에서 개인정보처리방침, 앱 액세스, 광고를 먼저 완료한다.
4. 콘텐츠 등급과 타겟층을 완료한다.
5. 데이터 보안, 정부 앱, 금융 기능, 건강 선언을 완료한다.
6. 카테고리/연락처와 스토어 등록정보를 저장한다.
7. AAB를 내부 테스트에 올리고 사전 출시 보고서 후 비공개/프로덕션 단계로 진행한다.

## 근거 자료

- Google Play 앱 검토 준비: https://support.google.com/googleplay/android-developer/answer/9859455
- 타겟층 설정: https://support.google.com/googleplay/android-developer/answer/9867159
- 콘텐츠 등급: https://support.google.com/googleplay/android-developer/answer/9859655
- 정부 앱 선언: https://support.google.com/googleplay/android-developer/answer/9514050
- 금융 기능 선언: https://support.google.com/googleplay/android-developer/answer/13849271
- 건강 앱 선언: https://support.google.com/googleplay/android-developer/answer/14738291
- 스토어 등록정보: https://support.google.com/googleplay/android-developer/answer/9859152
- Google Mobile Ads 데이터 공개: https://developers.google.com/admob/android/privacy/play-data-disclosure
