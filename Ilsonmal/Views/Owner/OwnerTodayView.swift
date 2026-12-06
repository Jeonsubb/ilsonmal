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
            Tab("대화", systemImage: "bubble.left.and.bubble.right.fill", value: OwnerTab.chat) {
                NavigationStack { OwnerChatList() }
            }
            Tab("근무", systemImage: "chart.bar.fill", value: OwnerTab.hours) {
                NavigationStack { HoursView() }
            }
            Tab("사람", systemImage: "person.2.fill", value: OwnerTab.people) {
                NavigationStack { PeopleView() }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(item: $state.route) { route in SheetHost(route: route) }
        .fullScreenCover(isPresented: $state.faceToFace) { FaceToFaceView() }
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
    private var weekHours: Double { site.workers.map { Rules.total($0.ownerHours) }.reduce(0, +) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                OwnerHeader()
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 4) {
                    Text("12월 11일 금요일")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text("오늘 \(site.workers.count)명이 함께 일해요")
                        .font(.system(size: 28, weight: .bold))
                }
                .padding(.horizontal, 4)

                if let a = site.alert {
                    HStack(spacing: 12) {
                        Pictogram(symbol: a.symbol, color: Theme.orange, size: 42)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(a.ko).font(.subheadline.weight(.bold))
                            Text("폭염 안내가 할 일 카드에 자동으로 붙어요").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .glassCard(radius: 24, tint: Theme.orange, padding: 12)
                }

                // 오늘 요약: 사람 + 숫자 세 개
                VStack(spacing: 18) {
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(site.workers) { w in
                            VStack(spacing: 8) {
                                Avatar(worker: w, size: 50, state: w.todayState)
                                VStack(spacing: 1) {
                                    Text(w.shortName).font(.caption.weight(.semibold)).lineLimit(1)
                                    Text(w.statusLabel).font(.caption2.weight(.medium))
                                        .foregroundStyle(w.statusColor)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    Divider().opacity(0.35)
                    HStack(spacing: 0) {
                        Metric(value: "\(arrived)/\(site.workers.count)", label: "출근")
                        Divider().frame(height: 30).opacity(0.35)
                        Metric(value: "\(understood)/\(site.workers.count)", label: "이해 확인")
                        Divider().frame(height: 30).opacity(0.35)
                        Metric(value: Rules.hours(weekHours) + "h", label: "이번 주 근무")
                    }
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 12)
                .glassEffect(.regular, in: .rect(cornerRadius: 28, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: "확인할 일", count: state.attentions.count)
                    GlassList {
                        ForEach(Array(state.attentions.enumerated()), id: \.element.id) { i, a in
                            AttentionRow(item: a)
                            if i < state.attentions.count - 1 { Divider().opacity(0.35).padding(.leading, 56) }
                        }
                    }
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
            .padding(.horizontal, 18)
            .padding(.bottom, 32)
        }
        .screen()
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct Metric: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

extension Worker {
    var statusLabel: String {
        switch todayState {
        case .ok: return "이해함"
        case .confused: return "모르겠음"
        case .problem: return "허가 확인"
        case .absent: return "출근 전"
        }
    }
    var statusColor: Color {
        switch todayState {
        case .ok: return Theme.accent
        case .confused: return Theme.blue
        case .problem: return Theme.red
        case .absent: return Theme.gray
        }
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
                Pictogram(symbol: item.symbol, color: color, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).font(.subheadline.weight(.semibold))
                    Text("\(item.worker.name) · \(item.detail)")
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 6)
                Text(item.action)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(color)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 12)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .demo("att.\(String(describing: item.kind))") { open() }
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
            StoreLogo(workplace: site.workplace, name: state.displayName, size: 46)
            VStack(alignment: .leading, spacing: 1) {
                Text(state.displayName).font(.headline)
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
