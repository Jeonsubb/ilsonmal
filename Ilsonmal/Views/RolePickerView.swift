import SwiftUI

struct RolePickerView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("일손말")
                        .font(.system(size: 40, weight: .bold))
                    Text("외국인과 함께 일하는 작은 일터의\n말과 근무 기록을 한곳에.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                .padding(.bottom, 18)
                .padding(.horizontal, 4)

                GlassEffectContainer(spacing: 14) {
                    VStack(spacing: 14) {
                        RoleCard(symbol: "storefront", title: "사장님",
                                 subtitle: "가게 · 농가 · 공장",
                                 detail: "오늘 할 일 보내기, 근무 기록, 허가 확인") { state.role = .owner }
                        RoleCard(symbol: "person.fill", title: "일하는 사람",
                                 subtitle: "Người lao động · Worker",
                                 detail: "내 언어로 할 일 보기, 출퇴근, 도움 요청") { state.role = .worker }
                        RoleCard(symbol: "building.columns", title: "기관 담당자",
                                 subtitle: "시군 · 농협 · 지원센터",
                                 detail: "관내 일터 현황, 고충 접수, 통역 연결") { state.role = .agency }
                    }
                }

                Text("시연용 가상 데이터")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 18)
            }
            .padding(20)
        }
        .screen()
    }
}

struct RoleCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 52, height: 52)
                    .glassEffect(.regular.tint(Theme.accent.opacity(0.15)), in: .circle)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.title3.weight(.semibold)).foregroundStyle(.primary)
                    Text(subtitle).font(.footnote.weight(.medium)).foregroundStyle(Theme.accent)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
    }
}
