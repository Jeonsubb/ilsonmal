import SwiftUI

struct RolePickerView: View {
    @Environment(AppState.self) private var state

    /// 첫 화면 글: 한국어가 기본, 언어를 고르면 그 말로
    private func r(_ ko: String, _ en: String, _ vi: String) -> String {
        guard let l = state.uiLang else { return ko }
        return tx(en, vi, l)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                HStack {
                    Spacer()
                    Menu {
                        Button("한국어") { state.uiLang = nil }
                        ForEach(Lang.allCases) { l in
                            Button(l.native) { state.uiLang = l; state.workerLang = l }
                        }
                    } label: {
                        Label(state.uiLang?.native ?? "한국어", systemImage: "globe")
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
                    Text(r("말이 달라도 일은 같이", "Different languages, working together", "Khác ngôn ngữ, cùng làm việc"))
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)
                .padding(.bottom, 6)

                GlassEffectContainer(spacing: 14) {
                    VStack(spacing: 12) {
                        RoleCard(symbol: "storefront.fill", color: Theme.accent,
                                 title: r("사장님으로 시작", "Start as an employer", "Bắt đầu với vai trò chủ"),
                                 subtitle: r("가게 · 농가 · 공장", "Shop · Farm · Factory", "Cửa hàng · Nông trại · Nhà máy")) { state.role = .owner }
                            .demo("role.owner") { state.role = .owner }
                        RoleCard(symbol: "person.fill", color: Theme.blue,
                                 title: r("일하는 사람으로 시작", "Start as a worker", "Bắt đầu với vai trò người lao động"),
                                 subtitle: state.uiLang == nil ? "\(Lang.allCases.count)개 언어 · Worker" : r("", "Your language", "Ngôn ngữ của bạn") + " · " + (state.uiLang?.native ?? "")) { state.role = .worker }
                        RoleCard(symbol: "building.columns.fill", color: Theme.gray,
                                 title: r("기관 담당자 로그인", "Agency staff login", "Đăng nhập cán bộ cơ quan"),
                                 subtitle: r("시군 · 농협 · 지원센터", "City · County · Support center", "Chính quyền · Hợp tác xã · Trung tâm hỗ trợ")) { state.role = .agency }
                    }
                }

                Button {
                    SignupDraft.shared.reset()
                    SignupDraft.shared.loginOnly = true
                    SignupDraft.shared.step = 1
                    state.role = .owner
                } label: {
                    Text(r("이미 쓰고 있어요 · ", "Already a member · ", "Đã có tài khoản · ")).foregroundStyle(.secondary) + Text(r("로그인", "Log in", "Đăng nhập")).foregroundStyle(Theme.accent).bold()
                }
                .font(.subheadline)
                .buttonStyle(.plain)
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
