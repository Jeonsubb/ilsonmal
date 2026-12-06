import SwiftUI

struct RolePickerView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                VStack(spacing: 14) {
                    Image(systemName: "bubble.left.and.text.bubble.right.fill")
                        .font(.system(size: 42, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 96)
                        .background(
                            LinearGradient(colors: [Theme.accent.opacity(0.8), Theme.accent],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: .rect(cornerRadius: 28))
                        .shadow(color: Theme.accent.opacity(0.3), radius: 16, y: 8)
                    Text("일손말").font(.system(size: 38, weight: .heavy))
                    Text("말이 달라도 일은 같이")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ForEach(["한국어", "Tiếng Việt", "English"], id: \.self) { l in
                            Text(l).font(.caption.weight(.semibold))
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .glassEffect(.regular, in: .capsule)
                        }
                    }
                }
                .padding(.top, 36)

                GlassEffectContainer(spacing: 14) {
                    VStack(spacing: 12) {
                        RoleCard(symbol: "storefront.fill", color: Theme.accent,
                                 title: "사장님", subtitle: "가게 · 농가 · 공장") { state.role = .owner }
                        RoleCard(symbol: "person.fill", color: Theme.blue,
                                 title: "일하는 사람", subtitle: "Người lao động · Worker") { state.role = .worker }
                        RoleCard(symbol: "building.columns.fill", color: Theme.gray,
                                 title: "기관 담당자", subtitle: "시군 · 농협 · 지원센터") { state.role = .agency }
                    }
                }
            }
            .padding(20)
        }
        .screen()
    }
}

struct RoleCard: View {
    let symbol: String
    let color: Color
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Pictogram(symbol: symbol, color: color, size: 56)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.title3.weight(.bold)).foregroundStyle(.primary)
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.right")
                    .font(.headline)
                    .foregroundStyle(color)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
    }
}
