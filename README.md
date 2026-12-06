# 일손말 (iOS 시제품 v0.1)

외국인과 함께 일하는 작은 일터(가게·농가·공장)를 위한 다국어 작업지시·근무기록 앱.

- SwiftUI, iOS 26 (Liquid Glass: `glassEffect`, `GlassEffectContainer`, `.glass` 버튼 스타일)
- `Ilsonmal/Engine`: 업종별 용어집, 지시→카드 변환(CardParser), 체류자격·근무시간·명세서 규칙(Rules), 시연 데이터
- `Ilsonmal/Views`: 사장님(오늘·할 일 보내기·근무·사람), 근로자(베트남어), 기관 화면, 시트(고용 전 확인·명세서·통역 연결)

## 실행
Xcode 26에서 `Ilsonmal.xcodeproj`를 열고 iPhone 시뮬레이터로 실행.

시연용 실행 인자 예: `-role owner -tab compose -workplace farm -compose sample`
(role: owner/worker/agency, tab: today/compose/hours/people/clock/help, workplace: shop/farm/factory,
compose: sample/unknown/sent, sheet: permit:s3 / payslip:s1 / interpreter:s4)

모든 사람·가게 이름과 수치는 시연용 가상 데이터. 체류 규정은 2026년 법무부 매뉴얼 기준 참고값.
