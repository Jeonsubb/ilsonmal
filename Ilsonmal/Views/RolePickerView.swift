import SwiftUI

struct RolePickerView: View {
    @Environment(AppState.self) private var state
    @State private var uiLang = "한국어"

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                HStack {
                    Spacer()
                    Menu {
                        ForEach(["한국어", "Tiếng Việt", "English"], id: \.self) { l in
                            Button(l) { uiLang = l }
                        }
                    } label: {
                        Label(uiLang, systemImage: "globe")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                    }
                    .glassEffect(.regular.interactive(), in: .capsule)
                }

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
                }
                .padding(.top, 8)
                .padding(.bottom, 6)

                GlassEffectContainer(spacing: 14) {
                    VStack(spacing: 12) {
                        RoleCard(symbol: "storefront.fill", color: Theme.accent,
                                 title: "사장님으로 시작", subtitle: "가게 · 농가 · 공장") { state.role = .owner }
                            .demo("role.owner") { state.role = .owner }
                        RoleCard(symbol: "person.fill", color: Theme.blue,
                                 title: "일하는 사람으로 시작", subtitle: "Người lao động · Worker") { state.role = .worker }
                        RoleCard(symbol: "building.columns.fill", color: Theme.gray,
                                 title: "기관 담당자 로그인", subtitle: "시군 · 농협 · 지원센터") { state.role = .agency }
                    }
                }

                Text("시작하면 이용약관과 개인정보 처리방침에 동의하게 돼요")
                    .font(.caption).foregroundStyle(.tertiary)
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
                Image(systemName: "arrow.right").font(.headline).foregroundStyle(color)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
    }
}

/// 사장님 가입: 어떤 일터인지 고른다 (업종에 맞는 용어집과 체류 규정이 켜짐)
struct BusinessTypePicker: View {
    @Environment(AppState.self) private var state

    private let items: [(Workplace, String, String, String)] = [
        (.shop, "음식점 · 카페 · 편의점", "유학생 · 재외동포 알바", "fork.knife"),
        (.farm, "농가 · 어가", "계절근로자", "leaf.fill"),
        (.factory, "제조 · 조선 협력사", "고용허가 근로자", "shippingbox.fill")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Button { state.role = .none } label: {
                    Image(systemName: "chevron.left").font(.headline).foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)

                VStack(alignment: .leading, spacing: 6) {
                    Text("어떤 일터인가요?").font(.system(size: 30, weight: .heavy))
                    Text("업종에 맞는 용어집과 체류 규정을 켜 드려요")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)

                GlassEffectContainer(spacing: 12) {
                    VStack(spacing: 12) {
                        ForEach(items, id: \.0) { it in
                            Button {
                                state.workplace = it.0
                                withAnimation(.smooth) { state.ownerReady = true }
                            } label: {
                                HStack(spacing: 16) {
                                    Pictogram(symbol: it.3, size: 60)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(it.1).font(.title3.weight(.bold)).foregroundStyle(.primary)
                                        Label(it.2, systemImage: "person.2.fill")
                                            .font(.subheadline).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right").font(.headline).foregroundStyle(.tertiary)
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
                            .demo("biz.\(it.0.rawValue)") {
                                state.workplace = it.0
                                withAnimation(.smooth) { state.ownerReady = true }
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .screen()
    }
}
