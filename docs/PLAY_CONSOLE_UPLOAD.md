# Google Play 업로드 절차

대상 코드: `1.0.0+5`, `com.immortalsnail.immortal_snail`. 이 문서는 실제 업로드나 출시 완료 기록이 아니다.

1. 현재 Play 앱의 패키지와 최고 versionCode를 확인한다. 이미 5가 사용됐다면 더 큰 값을 선택한다.
2. 원래 업로드 키를 안전한 로컬 경로에서 `android/key.properties`로 연결한다. 키를 Git이나 채팅에 공개하지 않는다. 새 키로 기존 업로드 키를 임의 교체하지 않는다.
3. Android API 36, 빌드 도구, NDK와 JDK를 준비하고 `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`를 실행한다.
4. `flutter build appbundle --release`로 `build/app/outputs/bundle/release/app-release.aab`를 만든다. Debug APK는 설치 검증용이며 Play 출시용 AAB를 대신하지 않는다.
5. bundletool validate, 업로드 인증서 지문 비교, 생성 APK의 ZIP·ELF 정렬과 16 KB 기기 호환을 검증한다.
6. 내부 테스트에 AAB를 올려 GPS, 재실행 복원, 지도, UMP, 광고 완료·취소, 정책 화면, 작은 화면을 확인한다. 사전 출시 보고서를 확인한다.
7. `docs/play` 문구·그래픽과 최종 앱의 실제 스크린샷 최소 2장을 Console에 입력한다.
8. 공개 정책 URL이 최신 앱의 영어·한국어 정책과 같은지 확인하고 앱 콘텐츠·IARC·대상 연령·광고·Data safety를 저장한다.
9. AdMob에서 앱 연결, UMP 메시지 게시, 광고 콘텐츠 제한, 개발자 도메인 루트 app-ads.txt 검증을 확인한다.
10. 해당 신규 개인 계정은 최소 12명이 연속 14일 참여하는 비공개 테스트와 프로덕션 권한 신청을 완료한다. 충족하지 않은 테스트를 완료했다고 작성하지 않는다.
11. 운영자가 국가·가격·계정 인증·연락처를 확인한 뒤 심사 제출과 출시를 진행한다.

자료의 GitHub 업로드, 정책 페이지 배포, Play AAB 업로드, 심사 승인과 실제 스토어 배포는 각각 별도 상태다. 최신 완료 여부는 PROJECT_STATUS.md를 확인한다.
