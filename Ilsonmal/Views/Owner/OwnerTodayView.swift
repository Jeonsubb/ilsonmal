import SwiftUI

struct OwnerTabs: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        TabView(selection: $state.ownerTab) {
            Tab("오늘", systemImage: "house.fill", value: OwnerTab.today) {
                NavigationStack { OwnerTodayView() }
            }
            Tab("할 일", systemImage: "paperplane.fill", value: OwnerTab.compose) {
                NavigationStack { ComposeView() }
            }
            Tab("근무", systemImage: "chart.bar.fill", value: OwnerTab.hours) {
                NavigationStack { HoursView() }
            }
            Tab("사람", systemImage: "person.2.fill", value: OwnerTab.people) {
                NavigationStack { PeopleView() }
            }
        }
        .sheet(item: $state.route) { route in SheetHost(route: route) }
    }
}

extension Worker {
    var todayState: AvatarState {
        if permit.isProblem { return .problem }
        switch ack {
        case .understood: return .ok
        case .confused: return .confused
        case .pending: return .absent
        }
    }
    var shortName: String { name.split(separator: " ").last.map(String.init) ?? name }
}

struct OwnerTodayView: View {
    @Environment(AppState.self) private var state

    private var site: Site { state.site }
    private var arrived: Int { site.workers.filter { $0.ack != .pending }.count }
    private var understood: Int { site.workers.filter { $0.ack == .understood }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                OwnerHeader()
                    .padding(.top, 8)

                Text("12월 11일 금요일")
                    .font(.system(size: 30, weight: .heavy))
                    .padding(.horizontal, 4)
                    .padding(.top, 2)

                // 오늘 함께 일하는 사람
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Label("오늘 근무", systemImage: "person.2.fill").font(.headline)
                        Spacer()
                        Text("\(arrived)/\(site.workers.count)명")
                            .font(.headline).monospacedDigit().foregroundStyle(Theme.accent)
                    }
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(site.workers) { w in
                            VStack(spacing: 8) {
                                Avatar(worker: w, size: 52, state: w.todayState)
                                Text(w.shortName).font(.caption.weight(.semibold)).lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    HStack(spacing: 14) {
                        Legend(color: Theme.accent, text: "이해함")
                        Legend(color: Theme.blue, text: "모르겠음")
                        Legend(color: Theme.red, text: "허가 문제")
                        Legend(color: Theme.gray, text: "미출근")
                    }
                    .frame(maxWidth: .infinity)
                }
                .glassCard()

                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        StatTile(symbol: "checkmark.bubble.fill", value: "\(understood)/\(site.workers.count)", label: "할 일 확인", color: Theme.accent)
                        StatTile(symbol: "bell.badge.fill", value: "\(state.attentions.count)", label: "확인할 일", color: Theme.orange)
                        StatTile(symbol: "clock.fill", value: Rules.hours(site.workers.map { Rules.total($0.ownerHours) }.reduce(0, +)) + "h", label: "이번 주 근무", color: Theme.blue)
                    }
                }

                SectionTitle(text: "확인할 일", count: state.attentions.count)
                VStack(spacing: 10) {
                    ForEach(state.attentions) { a in AttentionRow(item: a) }
                }

                Button {
                    state.ownerTab = .compose
                } label: {
                    Label("오늘 할 일 보내기", systemImage: "paperplane.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct Legend: View {
    let color: Color
    let text: String
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(.caption2).foregroundStyle(.secondary)
        }
    }
}

struct StatTile: View {
    let symbol: String
    let value: String
    let label: String
    var color: Color = Theme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .monospacedDigit()
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary).lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }
}

struct AttentionRow: View {
    @Environment(AppState.self) private var state
    let item: Attention

    var body: some View {
        let color = Theme.color(item.level)
        Button { open() } label: {
            HStack(spacing: 14) {
                Pictogram(symbol: item.symbol, color: color, size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(item.worker.name).font(.headline)
                        Text(item.worker.visa.code).font(.caption.weight(.bold)).foregroundStyle(.secondary)
                    }
                    Text(item.title).font(.subheadline.weight(.semibold)).foregroundStyle(color)
                    Text(item.detail).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 4)
                Text(item.action)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(color)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .glassEffect(.regular.tint(color.opacity(0.15)).interactive(), in: .capsule)
            }
            .padding(12)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 24))
    }

    private func open() {
        switch item.kind {
        case .permit: state.route = .permit(item.worker)
        case .confused: state.route = .interpreter(item.worker)
        case .limit, .mismatch: state.ownerTab = .hours
        }
    }
}


/// 가게 로고 + 이름 + 알림 + 내 정보
struct OwnerHeader: View {
    @Environment(AppState.self) private var state

    var body: some View {
        let site = state.site
        HStack(spacing: 12) {
            StoreLogo(workplace: site.workplace, name: site.name, size: 46)
            VStack(alignment: .leading, spacing: 1) {
                Text(site.name).font(.headline)
                Text("\(site.category) · \(site.place)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            Button { state.route = .notifications } label: {
                Image(systemName: "bell.fill")
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .frame(width: 46, height: 46)
                    .overlay(alignment: .topTrailing) {
                        Circle().fill(Theme.red).frame(width: 10, height: 10)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .offset(x: -9, y: 9)
                    }
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            Button { state.route = .settings } label: {
                Image(systemName: "person.fill")
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
        }
    }
}
