<div align="center">

<img src="docs/icon.png" width="96" alt="일손말 앱 아이콘">

# 일손말

**말이 달라도 일은 같이**

외국인과 함께 일하는 작은 일터(가게·농가·공장)를 위한<br>
다국어 작업지시·근무기록 iOS 앱

![시제품 v0.6](https://img.shields.io/badge/%EC%8B%9C%EC%A0%9C%ED%92%88-v0.6-1F7A55)
![iOS 26+](https://img.shields.io/badge/iOS-26%2B-000000?logo=apple&logoColor=white)
![Swift 5](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![SwiftUI Liquid Glass](https://img.shields.io/badge/SwiftUI-Liquid%20Glass-0A84FF)
![지원 언어 19개](https://img.shields.io/badge/%EC%A7%80%EC%9B%90%20%EC%96%B8%EC%96%B4-19%EA%B0%9C-2E8B63)
![외부 라이브러리 없음](https://img.shields.io/badge/%EC%99%B8%EB%B6%80%20%EB%9D%BC%EC%9D%B4%EB%B8%8C%EB%9F%AC%EB%A6%AC-%EC%97%86%EC%9D%8C-8E8E93)

</div>

> 2026년 지역사회 문제해결 아이디어 경진대회(전남대학교 창업중심대학사업단) 출품작<br>
> 팀: 전동훈, 이영민, 권윤재, 임도균 (부산대학교 정보컴퓨터공학부)

## 목차

- [화면 미리보기](#화면-미리보기)
- [주요 기능](#주요-기능)
- [지원 언어](#지원-언어)
- [구조](#구조)
- [실행](#실행)
- [알림](#알림)

## 화면 미리보기

### 사장님

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/role.jpg" width="160" alt="시작 화면"><br><sub>시작 화면</sub></td>
    <td align="center"><img src="docs/screenshots/owner-today.jpg" width="160" alt="오늘 현황"><br><sub>오늘 현황</sub></td>
    <td align="center"><img src="docs/screenshots/compose.jpg" width="160" alt="할 일 카드 만들기"><br><sub>할 일 카드 만들기</sub></td>
    <td align="center"><img src="docs/screenshots/coach.jpg" width="160" alt="모호한 지시 바꿔 쓰기"><br><sub>모호한 지시 바꿔 쓰기</sub></td>
  </tr>
</table>

### 근로자

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/worker-today.jpg" width="160" alt="오늘 할 일"><br><sub>오늘 할 일</sub></td>
    <td align="center"><img src="docs/screenshots/quiz.jpg" width="160" alt="이해 확인 문제"><br><sub>이해 확인 문제</sub></td>
    <td align="center"><img src="docs/screenshots/worker-clock.jpg" width="160" alt="출퇴근 기록"><br><sub>출퇴근 기록</sub></td>
    <td align="center"><img src="docs/screenshots/worker-help.jpg" width="160" alt="도움 요청"><br><sub>도움 요청</sub></td>
  </tr>
</table>

### 소통 3단계

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/chat.jpg" width="160" alt="번역 대화"><br><sub>번역 대화</sub></td>
    <td align="center"><img src="docs/screenshots/face-to-face.jpg" width="160" alt="마주 보고 말하기"><br><sub>마주 보고 말하기</sub></td>
    <td align="center"><img src="docs/screenshots/interpreter.jpg" width="160" alt="통역사 연결"><br><sub>통역사 연결</sub></td>
    <td align="center"><img src="docs/screenshots/interpreter-summary.jpg" width="160" alt="두 언어 통화 요약"><br><sub>두 언어 통화 요약</sub></td>
  </tr>
</table>

### 근무·임금·기관

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/hours.jpg" width="160" alt="이번 주 근무"><br><sub>이번 주 근무</sub></td>
    <td align="center"><img src="docs/screenshots/permit.jpg" width="160" alt="고용 전 허가 확인"><br><sub>고용 전 허가 확인</sub></td>
    <td align="center"><img src="docs/screenshots/payslip.jpg" width="160" alt="임금명세서 초안"><br><sub>임금명세서 초안</sub></td>
    <td align="center"><img src="docs/screenshots/agency.jpg" width="160" alt="기관 화면"><br><sub>기관 화면</sub></td>
  </tr>
</table>

### 다국어

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/languages.jpg" width="160" alt="언어 선택"><br><sub>언어 선택</sub></td>
    <td align="center"><img src="docs/screenshots/worker-km.jpg" width="160" alt="크메르어 화면"><br><sub>크메르어</sub></td>
    <td align="center"><img src="docs/screenshots/worker-ur.jpg" width="160" alt="우르두어 화면"><br><sub>우르두어 (오른쪽→왼쪽)</sub></td>
    <td align="center"><img src="docs/screenshots/clock-ru.jpg" width="160" alt="러시아어 화면"><br><sub>러시아어</sub></td>
  </tr>
</table>

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| **가입·로그인** | 사장님(업종 → 휴대폰 인증 → 일터 정보 → 약관 → 초대 코드·QR), 근로자(언어 → 초대 코드 → 일터 확인 → 휴대폰 인증, 비밀번호 없음), 기관 계정. 로그인 유지 |
| **할 일 카드** | 한국어 지시를 업종별 용어집으로 나눠 그림이 붙은 근로자 언어 카드로 변환. "대충·알아서"처럼 모호한 지시는 보내지 않고 쉬운 한국어 문장 제안 |
| **이해 확인** | "이해했어요" 뒤 안전 항목 그림 문제 |
| **소통 3단계** | 번역 대화(자주 쓰는 말, "다쳤어요" 긴급 알림) → 마주 보고 말하기(화면 위아래 분할) → 사람 통역사 3자 통화와 두 언어 통화 요약 |
| **근무·임금** | 양쪽 출퇴근 기록 대조, 체류자격별 허용 시간 알림, 고용 전 허가 확인, 두 언어 임금명세서 초안 |
| **기관 화면** | 관내 일터 현황, 근로자 고충(원문 + 한국어 요약) |

## 지원 언어

19개 언어를 지원하며, 근로자 화면 전체가 선택한 언어로 전환됩니다. 우르두어는 오른쪽→왼쪽으로 표시합니다.

- **고용허가제 송출국 17개국 언어**: 베트남어 · 필리핀어 · 중국어 · 태국어 · 인도네시아어 · 크메르어 · 네팔어 · 미얀마어 · 우즈베크어 · 몽골어 · 싱할라어 · 벵골어 · 우르두어 · 키르기스어 · 타지크어 · 라오어 · 테툼어
- **추가 언어**: 영어 · 러시아어

## 구조

```
Ilsonmal/
├── App/            앱 진입점, 전역 상태(AppState), 테마(Theme), 음성 입력(SpeechInput), 시연 자동 재생(DemoDirector)
├── Engine/         용어집(Glossary), 지시→카드 변환(CardParser), 체류·근무·명세서 규칙(Rules),
│                   대화·통역(Talk), 번역 표(L10n), 시연 데이터(DemoData)
├── Views/          가입(Auth), 대화(Chat), 기관(AgencyView), 내 정보·알림(Account),
│   │               시트(Sheets: 고용 전 확인·명세서·통역 연결)
│   ├── Owner/      사장님: 오늘 · 할 일 · 근무 · 사람
│   └── Worker/     근로자: 오늘 · 대화 · 근무 · 도움
├── Resources/      번역 표 원본(l10n.json)
└── Assets.xcassets 앱 아이콘, 강조 색
```

SwiftUI, iOS 26 Liquid Glass(`glassEffect`, `GlassEffectContainer`)로 구현했으며 외부 라이브러리를 사용하지 않습니다.

## 실행

Xcode 26에서 `Ilsonmal.xcodeproj`를 열고 iPhone 시뮬레이터로 실행합니다.

시연용 실행 인자를 주면 원하는 화면에서 바로 시작할 수 있습니다.

| 실행 인자 | 시작 화면 |
| --- | --- |
| `-role worker -workerSite farm -wlang km` | 농가 근로자 화면(크메르어) |
| `-role owner -tab compose -workplace farm -compose unknown` | 농가 사장님의 할 일 보내기 화면(모호한 지시 예시) |
| `-autoplay owner` (`worker` · `hours` · `agency`) | 시연 영상 촬영용 자동 재생 |

## 알림

모든 사람·가게·기관 이름과 수치는 시연용 가상 데이터입니다. 인증번호·서버·통화 연결은 시연용이며, 체류 규정은 2026년 법무부 매뉴얼 기준 참고값입니다(최종 판단은 관할 기관).
