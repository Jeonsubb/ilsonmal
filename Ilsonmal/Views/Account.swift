import SwiftUI

/// 가게 로고 (업종 색 + 첫 글자)
struct StoreLogo: View {
    let workplace: Workplace
    let name: String
    var size: CGFloat = 46

    private var color: Color {
        switch workplace {
        case .shop: return Color(red: 0.93, green: 0.50, blue: 0.22)
        case .farm: return Color(red: 0.27, green: 0.62, blue: 0.33)
        case .factory: return Color(red: 0.34, green: 0.42, blue: 0.80)
        }
    }

    var body: some View {
        Text(String(name.prefix(1)))
            .font(.system(size: size * 0.44, weight: .heavy))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: [color.opacity(0.8), color], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: .rect(cornerRadius: size * 0.3))
    }
}

struct SettingsRow: View {
    let symbol: String
    let color: Color
    let title: String
    var value: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(color, in: .rect(cornerRadius: 9))
            Text(title).font(.body)
            Spacer()
            if let value { Text(value).font(.subheadline).foregroundStyle(.secondary) }
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 9)
    }
}

// MARK: - 사장님 내 정보

struct SettingsSheet: View {
    @Environment(AppState.self) private var state

    var body: some View {
        let site = state.site
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    StoreLogo(workplace: site.workplace, name: site.name, size: 72)
                    Text(site.name).font(.title2.bold())
                    Text("대표 \(site.owner) · \(site.bizNo)").font(.subheadline).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Chip(text: site.category, color: Theme.accent)
                        Chip(text: "직원 \(site.workers.count)명", color: Theme.blue)
                    }
                }
                .frame(maxWidth: .infinity)
                .glassCard()

                VStack(spacing: 0) {
                    SettingsRow(symbol: "storefront.fill", color: Theme.accent, title: "사업장 정보", value: site.place)
                    Divider().opacity(0.4)
                    SettingsRow(symbol: "text.book.closed.fill", color: Color(red: 0.93, green: 0.50, blue: 0.22), title: "우리 일터 용어집", value: "기본 + 12개")
                    Divider().opacity(0.4)
                    SettingsRow(symbol: "doc.text.fill", color: Theme.blue, title: "임금명세서 보관함", value: "11월 4건")
                    Divider().opacity(0.4)
                    SettingsRow(symbol: "phone.connection.fill", color: Theme.accent, title: "통역 연결 내역", value: "이번 달 3건")
                }
                .glassCard(padding: 14)

                VStack(spacing: 0) {
                    SettingsRow(symbol: "bell.badge.fill", color: Theme.red, title: "알림", value: "켜짐")
                    Divider().opacity(0.4)
                    SettingsRow(symbol: "creditcard.fill", color: Color(red: 0.80, green: 0.58, blue: 0.16), title: "이용 요금", value: "월 9,900원")
                    Divider().opacity(0.4)
                    SettingsRow(symbol: "questionmark.circle.fill", color: Theme.gray, title: "고객센터")
                }
                .glassCard(padding: 14)

                Button(role: .destructive) { state.logout() } label: {
                    Text("로그아웃").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                .controlSize(.large)

                Text("일손말 0.2").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("내 정보")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

// MARK: - 알림

struct NotificationItem: Identifiable {
    let id = UUID()
    let symbol: String
    let color: Color
    let title: String
    let detail: String
    let time: String
}

struct NotificationsSheet: View {
    @Environment(AppState.self) private var state

    private var items: [NotificationItem] {
        let w = state.site.workers
        var out: [NotificationItem] = []
        for x in w where x.ack == .understood {
            out.append(NotificationItem(symbol: "checkmark.bubble.fill", color: Theme.accent,
                                        title: "\(x.name)님이 할 일을 확인했어요", detail: "오늘 할 일 · \(x.lang.native)", time: "09:14"))
        }
        for x in w where x.ack == .confused {
            out.append(NotificationItem(symbol: "questionmark.bubble.fill", color: Theme.blue,
                                        title: "\(x.name)님이 \"모르겠음\"을 눌렀어요", detail: "통역사 연결 가능", time: "09:16"))
        }
        for a in state.attentions where a.kind == .mismatch {
            out.append(NotificationItem(symbol: "clock.badge.exclamationmark.fill", color: Theme.orange,
                                        title: "\(a.worker.name)님 근무 기록이 달라요", detail: a.detail, time: "어제"))
        }
        for a in state.attentions where a.kind == .limit {
            out.append(NotificationItem(symbol: "hourglass", color: Theme.orange,
                                        title: "\(a.worker.name)님 허가 시간 초과 예정", detail: a.detail, time: "어제"))
        }
        out.append(NotificationItem(symbol: "doc.text.fill", color: Theme.blue,
                                    title: "11월 임금명세서 초안이 준비됐어요", detail: "양쪽 확인 후 보내기", time: "12.1"))
        return out
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("오늘").font(.headline).padding(.horizontal, 4)
                GlassList {
                    ForEach(Array(items.enumerated()), id: \.element.id) { i, it in
                        HStack(spacing: 12) {
                            Pictogram(symbol: it.symbol, color: it.color, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(it.title).font(.subheadline.weight(.semibold))
                                Text(it.detail).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer(minLength: 0)
                            Text(it.time).font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 11)
                        if i < items.count - 1 { Divider().opacity(0.35).padding(.leading, 52) }
                    }
                }
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("알림")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

// MARK: - 근로자 내 정보 (베트남어)

private func visaName(_ v: Visa, _ l: Lang) -> String {
    switch v.code {
    case "D-2": return tx("Student", "Du học", l)
    case "D-4": return tx("Language study", "Học tiếng", l)
    case "E-8": return tx("Seasonal worker", "Lao động thời vụ", l)
    case "E-9": return tx("EPS worker", "Lao động EPS", l)
    case "F-6": return tx("Marriage migrant", "Kết hôn di trú", l)
    default: return v.code
    }
}

struct WorkerProfileSheet: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        let me = state.me
        let l = state.workerLang
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    Avatar(worker: me, size: 72)
                    Text(me.nameLocal).font(.title2.bold())
                    Text("\(state.mySite.name) · \(state.mySite.place)").font(.subheadline).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Chip(text: "\(me.visa.code) \(visaName(me.visa, l))", color: Theme.accent)
                        Chip(text: l.native, color: Theme.blue)
                    }
                }
                .frame(maxWidth: .infinity)
                .glassCard()

                VStack(spacing: 0) {
                    if me.visa.needsPermit {
                        SettingsRow(symbol: "checkmark.seal.fill", color: Theme.accent, title: tx("Part-time work permit", "Giấy phép làm thêm", l), value: "~ 28.02.2027")
                        Divider().opacity(0.4)
                        SettingsRow(symbol: "hourglass", color: Theme.orange, title: tx("Allowed hours", "Giờ được phép", l), value: tx("{n} h/week", "{n} giờ/tuần", l, ["n": "25"]))
                        Divider().opacity(0.4)
                    } else {
                        SettingsRow(symbol: "calendar", color: Theme.accent, title: tx("Contract", "Hợp đồng", l),
                                    value: me.visa.code == "E-8" ? tx("5 months · until {d}", "5 tháng · đến {d}", l, ["d": "30.04"]) : tx("1 year", "1 năm", l))
                        Divider().opacity(0.4)
                        SettingsRow(symbol: "house.fill", color: Theme.orange, title: tx("Housing", "Chỗ ở", l),
                                    value: me.visa.code == "E-8" ? tx("Provided by employer", "Nhà chủ cung cấp", l) : tx("Own arrangement", "Tự lo", l))
                        Divider().opacity(0.4)
                    }
                    SettingsRow(symbol: "doc.text.fill", color: Theme.blue, title: tx("Payslips", "Phiếu lương", l), value: "4")
                    Divider().opacity(0.4)
                    Menu {
                        ForEach(Lang.allCases) { x in
                            Button(x.native) { state.workerLang = x; state.save() }
                        }
                    } label: {
                        SettingsRow(symbol: "globe", color: Theme.gray, title: tx("Language", "Ngôn ngữ", l), value: l.native)
                    }
                    .buttonStyle(.plain)
                }
                .glassCard(padding: 14)

                Button(role: .destructive) { state.logout() } label: {
                    Text(tx("Log out", "Đăng xuất", l)).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle(tx("Me", "Tôi", l))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}
