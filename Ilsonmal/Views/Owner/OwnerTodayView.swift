import SwiftUI

struct OwnerTabs: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        TabView(selection: $state.ownerTab) {
            Tab("오늘", systemImage: "sun.max", value: OwnerTab.today) {
                NavigationStack { OwnerTodayView() }
            }
            Tab("할 일 보내기", systemImage: "text.bubble", value: OwnerTab.compose) {
                NavigationStack { ComposeView() }
            }
            Tab("근무", systemImage: "clock", value: OwnerTab.hours) {
                NavigationStack { HoursView() }
            }
            Tab("사람", systemImage: "person.2", value: OwnerTab.people) {
                NavigationStack { PeopleView() }
            }
        }
        .sheet(item: $state.route) { route in SheetHost(route: route) }
    }
}

struct WorkplacePicker: View {
    @Environment(AppState.self) private var state

    var body: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(Workplace.allCases) { wp in
                    let on = state.workplace == wp
                    Button {
                        withAnimation(.smooth) { state.workplace = wp }
                    } label: {
                        Label(wp.label, systemImage: wp.symbol)
                            .font(.subheadline.weight(on ? .semibold : .regular))
                            .foregroundStyle(on ? Color.white : Color.primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(on ? .regular.tint(Theme.accent).interactive() : .regular.interactive(), in: .capsule)
                }
            }
        }
    }
}

struct OwnerTodayView: View {
    @Environment(AppState.self) private var state

    private var site: Site { state.site }
    private var arrived: Int { site.workers.filter { $0.ack != .pending }.count }
    private var understood: Int { site.workers.filter { $0.ack == .understood }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(site.name).font(.largeTitle.bold())
                    Text("\(site.place) · 금요일 오전 9:10")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)

                WorkplacePicker()

                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        StatTile(value: "\(arrived)/\(site.workers.count)", label: "출근", color: .primary)
                        StatTile(value: "\(understood)/\(site.workers.count)", label: "할 일 확인", color: .primary)
                        StatTile(value: "\(state.attentions.count)", label: "확인할 일",
                                 color: state.attentions.isEmpty ? Theme.accent : Theme.orange)
                    }
                }

                SectionTitle(text: "확인할 일", trailing: "급한 순서")
                VStack(spacing: 10) {
                    ForEach(state.attentions) { a in AttentionRow(item: a) }
                }

                Button {
                    state.ownerTab = .compose
                } label: {
                    Label("오늘 할 일 보내기", systemImage: "paperplane.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .toolbar { ToolbarItem(placement: .topBarTrailing) { RoleSwitchButton() } }
    }
}

struct StatTile: View {
    let value: String
    let label: String
    var color: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(color)
                .monospacedDigit()
            Text(label).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
    }
}

struct AttentionRow: View {
    @Environment(AppState.self) private var state
    let item: Attention

    var body: some View {
        let color = Theme.color(item.level)
        HStack(alignment: .top, spacing: 12) {
            Capsule().fill(color).frame(width: 4).padding(.vertical, 2)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(item.worker.name).font(.subheadline.weight(.semibold))
                    VisaChip(visa: item.worker.visa)
                }
                Text(item.title).font(.headline).foregroundStyle(color)
                Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button(item.action) { open() }
                .buttonStyle(.glass)
                .controlSize(.small)
                .font(.footnote.weight(.semibold))
        }
        .glassCard(radius: 22, padding: 14)
    }

    private func open() {
        switch item.kind {
        case .permit: state.route = .permit(item.worker)
        case .confused: state.route = .interpreter(item.worker)
        case .limit, .mismatch: state.ownerTab = .hours
        }
    }
}
