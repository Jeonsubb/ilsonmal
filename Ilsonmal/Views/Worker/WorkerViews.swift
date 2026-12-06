import SwiftUI
import AVFoundation

struct WorkerTabs: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        TabView(selection: $state.workerTab) {
            Tab("Hôm nay", systemImage: "house.fill", value: WorkerTab.today) {
                NavigationStack { WorkerTodayView() }
            }
            Tab("Giờ làm", systemImage: "clock.fill", value: WorkerTab.clock) {
                NavigationStack { WorkerClockView() }
            }
            Tab("Trợ giúp", systemImage: "hand.raised.fill", value: WorkerTab.help) {
                NavigationStack { WorkerHelpView() }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(item: $state.route) { route in SheetHost(route: route) }
    }
}

final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()
    func speak(_ text: String, voice: String) {
        synth.stopSpeaking(at: .immediate)
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: voice)
        u.rate = 0.45
        synth.speak(u)
    }
}

struct WorkerTodayView: View {
    @Environment(AppState.self) private var state
    @State private var showKorean = false

    private var me: Worker { state.me }
    private var card: WorkCard { CardParser.parse(DemoData.shop.sample, workplace: .shop) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Thứ Sáu · Moa").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                        Text("Xin chào, \(me.shortName)").font(.system(size: 32, weight: .heavy))
                    }
                    Spacer()
                    Button { state.route = .workerProfile } label: {
                        Avatar(worker: me, size: 46)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
                .padding(.top, 8)

                if let s = Rules.limitStatus(me), s.willExceed {
                    HStack(spacing: 12) {
                        RingGauge(value: s.used, limit: s.limit, color: Theme.orange, lineWidth: 6)
                            .frame(width: 40, height: 40)
                            .overlay(Image(systemName: "hourglass").font(.caption.weight(.bold)).foregroundStyle(Theme.orange))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(Rules.hours(s.used))/\(Rules.hours(s.limit)) giờ tuần này")
                                .font(.headline).foregroundStyle(Theme.orange)
                            Text("Hôm nay +\(Rules.hours(s.planned)) giờ → vượt giấy phép")
                                .font(.subheadline)
                        }
                        Spacer(minLength: 0)
                    }
                    .glassCard(radius: 24, tint: Theme.orange, padding: 14)
                }

                HStack(spacing: 8) {
                    Text("Việc hôm nay").font(.title3.weight(.bold))
                    Spacer()
                    Button {
                        let text = card.steps.map { $0.line(.vi) }.joined(separator: ". ")
                            + ". " + card.cautions.map { $0.vi }.joined(separator: ". ")
                        Speaker.shared.speak(text, voice: "vi-VN")
                    } label: {
                        Label("Nghe", systemImage: "speaker.wave.2.fill")
                            .font(.caption.weight(.bold)).foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.tint(Theme.accent).interactive(), in: .capsule)
                    .demo("worker.listen")
                    Button { withAnimation(.smooth) { showKorean.toggle() } } label: {
                        Text(showKorean ? "한국어 ✓" : "한국어").font(.caption.weight(.bold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .padding(.horizontal, 4)

                ForEach(card.steps) { step in
                    StepTile(step: step, lang: .vi, showKorean: showKorean, big: true)
                }
                CautionChips(cautions: card.cautions, lang: .vi)

                AckButtons()
                    .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .demoScroll("workerToday")
        .screen()
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct AckButtons: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(spacing: 10) {
            if state.workerAck == .understood {
                Label("Đã báo chủ quán", systemImage: "checkmark.circle.fill")
                    .font(.headline).foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity)
                    .glassCard(radius: 22, tint: Theme.accent, padding: 12)
            }
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    BigAck(symbol: "hand.thumbsup.fill", title: "Tôi hiểu", color: Theme.accent,
                           selected: state.workerAck == .understood) {
                        withAnimation(.smooth) { state.workerAck = .understood }
                    }
                    BigAck(symbol: "questionmark", title: "Chưa hiểu", color: Theme.blue,
                           selected: state.workerAck == .confused) {
                        withAnimation(.smooth) { state.workerAck = .confused }
                        state.route = .interpreter(state.me)
                    }
                    .demo("ack.confused") {
                        withAnimation(.smooth) { state.workerAck = .confused }
                        state.route = .interpreter(state.me)
                    }
                }
            }
        }
    }
}

struct BigAck: View {
    let symbol: String
    let title: String
    let color: Color
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 30, weight: .semibold))
                Text(title).font(.headline)
            }
            .foregroundStyle(selected ? .white : color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(selected ? .regular.tint(color).interactive() : .regular.tint(color.opacity(0.12)).interactive(),
                     in: .rect(cornerRadius: 26))
    }
}

struct WorkerClockView: View {
    @Environment(AppState.self) private var state
    private var me: Worker { state.me }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let s = Rules.limitStatus(me) {
                    let c = s.willExceed ? Theme.orange : Theme.accent
                    ZStack {
                        RingGauge(value: s.used, limit: s.limit, color: c, lineWidth: 18)
                        VStack(spacing: 2) {
                            Text(Rules.hours(s.used)).font(.system(size: 54, weight: .heavy)).monospacedDigit()
                            Text("/ \(Rules.hours(s.limit)) giờ").font(.headline).foregroundStyle(.secondary)
                            Text("T2 – T6").font(.caption.weight(.semibold)).foregroundStyle(c)
                        }
                    }
                    .frame(width: 210, height: 210)
                    .padding(.top, 6)
                }

                GlassEffectContainer(spacing: 12) {
                    HStack(spacing: 12) {
                        ClockButton(title: "Bắt đầu", symbol: "play.fill", time: state.clockIn, color: Theme.accent) {
                            state.clockIn = "10:58"
                        }
                        .demo("clock.start") { withAnimation(.smooth) { state.clockIn = "10:58" } }
                        ClockButton(title: "Nghỉ", symbol: "cup.and.saucer.fill", time: state.breakAt, color: Theme.blue) {
                            state.breakAt = "14:30"
                        }
                        .demo("clock.break") { withAnimation(.smooth) { state.breakAt = "14:30" } }
                        ClockButton(title: "Kết thúc", symbol: "stop.fill", time: state.clockOut, color: Theme.red) {
                            state.clockOut = "15:02"
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Tuần này").font(.headline)
                        Spacer()
                        Label("Chủ quán cũng ghi", systemImage: "person.2.fill")
                            .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    }
                    WeekBars(owner: me.ownerHours, mine: me.selfHours,
                             plannedDay: me.planned?.day, plannedHours: me.planned?.hours ?? 0,
                             labels: Rules.daysVi)
                }
                .glassCard()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle("Giờ làm")
    }
}

struct ClockButton: View {
    let title: String
    let symbol: String
    let time: String?
    let color: Color
    let action: () -> Void

    var body: some View {
        Button {
            withAnimation(.smooth) { action() }
        } label: {
            VStack(spacing: 10) {
                Image(systemName: time == nil ? symbol : "checkmark")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(time == nil ? .white : color)
                    .frame(width: 64, height: 64)
                    .background(time == nil ? color : color.opacity(0.15), in: .circle)
                Text(title).font(.subheadline.weight(.bold)).foregroundStyle(.primary)
                Text(time ?? " ").font(.caption.weight(.semibold)).foregroundStyle(.secondary).monospacedDigit()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
        .disabled(time != nil)
    }
}

struct WorkerHelpView: View {
    @Environment(AppState.self) private var state
    @State private var category = 0
    @State private var text = "Tôi có được nhận phụ cấp ngày nghỉ hằng tuần không?"
    private let categories: [(String, String)] = [
        ("creditcard.fill", "Lương"), ("house.fill", "Chỗ ở"), ("cross.case.fill", "Sức khỏe"),
        ("exclamationmark.triangle.fill", "An toàn"), ("briefcase.fill", "Công việc"), ("ellipsis", "Khác")
    ]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(categories.indices, id: \.self) { i in
                        let on = i == category
                        Button { category = i } label: {
                            VStack(spacing: 8) {
                                Image(systemName: categories[i].0).font(.title2)
                                Text(categories[i].1).font(.subheadline.weight(.semibold))
                            }
                            .foregroundStyle(on ? .white : Theme.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(on ? .regular.tint(Theme.accent).interactive() : .regular.interactive(),
                                     in: .rect(cornerRadius: 22))
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    TextEditor(text: $text)
                        .frame(minHeight: 84)
                        .scrollContentBackground(.hidden)
                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                        Text("Chủ quán không xem được")
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
                .glassCard()

                Button {
                    withAnimation(.smooth) { state.helpSent = true }
                } label: {
                    Label(state.helpSent ? "Đã gửi · 18:20" : "Gửi", systemImage: state.helpSent ? "checkmark" : "paperplane.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .disabled(state.helpSent)

                HStack(spacing: 12) {
                    Button { state.route = .payslip(state.me, .vi) } label: {
                        SquareTile(symbol: "doc.text.fill", title: "Phiếu lương", color: Theme.blue)
                    }
                    Button { state.route = .interpreter(state.me) } label: {
                        SquareTile(symbol: "phone.fill", title: "Phiên dịch", color: Theme.accent)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle("Trợ giúp")
    }
}

struct SquareTile: View {
    let symbol: String
    let title: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Pictogram(symbol: symbol, color: color, size: 46)
            Text(title).font(.headline).foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
    }
}
