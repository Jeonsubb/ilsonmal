import SwiftUI
import AVFoundation

struct WorkerTabs: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        let lang = state.workerLang
        TabView(selection: $state.workerTab) {
            Tab(tx("Today", "Hôm nay", lang), systemImage: "house.fill", value: WorkerTab.today) {
                NavigationStack { WorkerTodayView() }
            }
            Tab(tx("Messages", "Tin nhắn", lang), systemImage: "bubble.left.and.bubble.right.fill", value: WorkerTab.chat) {
                NavigationStack { WorkerChatView() }
            }
            Tab(tx("Hours", "Giờ làm", lang), systemImage: "clock.fill", value: WorkerTab.clock) {
                NavigationStack { WorkerClockView() }
            }
            Tab(tx("Help", "Trợ giúp", lang), systemImage: "hand.raised.fill", value: WorkerTab.help) {
                NavigationStack { WorkerHelpView() }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(item: $state.route) { route in SheetHost(route: route).environment(\.layoutDirection, lang.rtl ? .rightToLeft : .leftToRight) }
        .environment(\.layoutDirection, lang.rtl ? .rightToLeft : .leftToRight)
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
    private var lang: Lang { state.workerLang }
    private var card: WorkCard { CardParser.parse(state.mySite.sample, site: state.mySite) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tx("Friday", "Thứ Sáu", lang) + " · " + state.mySite.name).font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                        Text(tx("Hello, {name}", "Xin chào, {name}", lang, ["name": me.shortName])).font(.system(size: 32, weight: .heavy))
                    }
                    Spacer()
                    Button { state.route = .workerProfile } label: {
                        Avatar(worker: me, size: 46)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
                .padding(.top, 8)

                if let a = state.mySite.alert {
                    HStack(spacing: 12) {
                        Pictogram(symbol: a.symbol, color: Theme.orange, size: 42)
                        Text(lang == .vi ? a.vi : L.t(a.en, lang)).font(.headline).foregroundStyle(Theme.orange)
                        Spacer(minLength: 0)
                    }
                    .glassCard(radius: 24, tint: Theme.orange, padding: 12)
                }

                if let s = Rules.limitStatus(me), s.willExceed {
                    HStack(spacing: 12) {
                        RingGauge(value: s.used, limit: s.limit, color: Theme.orange, lineWidth: 6)
                            .frame(width: 40, height: 40)
                            .overlay(Image(systemName: "hourglass").font(.caption.weight(.bold)).foregroundStyle(Theme.orange))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tx("{u}/{l} hours this week", "{u}/{l} giờ tuần này", lang, ["u": Rules.hours(s.used), "l": Rules.hours(s.limit)]))
                                .font(.headline).foregroundStyle(Theme.orange)
                            Text(tx("Today +{h} h → over your permit", "Hôm nay +{h} giờ → vượt giấy phép", lang, ["h": Rules.hours(s.planned)]))
                                .font(.subheadline)
                        }
                        Spacer(minLength: 0)
                    }
                    .glassCard(radius: 24, tint: Theme.orange, padding: 14)
                }

                HStack(spacing: 8) {
                    Text(tx("Today's tasks", "Việc hôm nay", lang)).font(.title3.weight(.bold))
                    Spacer()
                    Button {
                        let text = card.steps.map { $0.line(lang) }.joined(separator: ". ")
                            + ". " + card.cautions.map { $0.text(lang) }.joined(separator: ". ")
                        Speaker.shared.speak(text, voice: lang.voice)
                    } label: {
                        Label(tx("Listen", "Nghe", lang), systemImage: "speaker.wave.2.fill")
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
                    StepTile(step: step, lang: lang, showKorean: showKorean, big: true)
                }
                CautionChips(cautions: card.cautions, lang: lang)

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
            if state.quiz == .asking || state.quiz == .missed {
                QuizCard()
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            if state.quiz == .passed {
                Label(tx("Understood · Employer notified", "Hiểu đúng · Đã báo chủ", state.workerLang), systemImage: "checkmark.seal.fill")
                    .font(.headline).foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity)
                    .glassCard(radius: 22, tint: Theme.accent, padding: 12)
                    .transition(.opacity)
            }
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    BigAck(symbol: "hand.thumbsup.fill", title: tx("I understand", "Tôi hiểu", state.workerLang), color: Theme.accent,
                           selected: state.workerAck == .understood) {
                        withAnimation(.smooth) { state.workerAck = .understood; if state.quiz == .none { state.quiz = .asking } }
                    }
                    .demo("ack.ok") {
                        withAnimation(.smooth) { state.workerAck = .understood; if state.quiz == .none { state.quiz = .asking } }
                    }
                    BigAck(symbol: "questionmark", title: tx("Not clear", "Chưa hiểu", state.workerLang), color: Theme.blue,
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
    private var lang: Lang { state.workerLang }
    private var startTime: String { state.workerSite == .shop ? "10:58" : "06:02" }
    private var breakTime: String { state.workerSite == .shop ? "14:30" : "12:00" }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if Rules.limitStatus(me) == nil {
                    let mine = Rules.total(me.selfHours), boss = Rules.total(me.ownerHours)
                    VStack(spacing: 8) {
                        Text(Rules.hours(mine)).font(.system(size: 64, weight: .heavy)).monospacedDigit()
                        Text(tx("hours this week · my record", "giờ tuần này · tôi ghi", lang)).font(.headline).foregroundStyle(.secondary)
                        if mine != boss {
                            Label(tx("Employer: {b} h · {d} h difference", "Chủ ghi {b} giờ · chênh {d} giờ", lang, ["b": Rules.hours(boss), "d": Rules.hours(mine - boss)]), systemImage: "exclamationmark.circle.fill")
                                .font(.subheadline.weight(.bold)).foregroundStyle(Theme.orange)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(Theme.orange.opacity(0.12), in: .capsule)
                        }
                    }
                    .padding(.vertical, 10)
                }
                if let s = Rules.limitStatus(me) {
                    let c = s.willExceed ? Theme.orange : Theme.accent
                    ZStack {
                        RingGauge(value: s.used, limit: s.limit, color: c, lineWidth: 18)
                        VStack(spacing: 2) {
                            Text(Rules.hours(s.used)).font(.system(size: 54, weight: .heavy)).monospacedDigit()
                            Text(tx("/ {n} h", "/ {n} giờ", lang, ["n": Rules.hours(s.limit)])).font(.headline).foregroundStyle(.secondary)
                            Text(tx("Mon – Fri", "T2 – T6", lang)).font(.caption.weight(.semibold)).foregroundStyle(c)
                        }
                    }
                    .frame(width: 210, height: 210)
                    .padding(.top, 6)
                }

                GlassEffectContainer(spacing: 12) {
                    HStack(spacing: 12) {
                        ClockButton(title: tx("Start", "Bắt đầu", lang), symbol: "play.fill", time: state.clockIn, color: Theme.accent) {
                            state.clockIn = startTime
                        }
                        .demo("clock.start") { withAnimation(.smooth) { state.clockIn = startTime } }
                        ClockButton(title: tx("Break", "Nghỉ", lang), symbol: "cup.and.saucer.fill", time: state.breakAt, color: Theme.blue) {
                            state.breakAt = breakTime
                        }
                        .demo("clock.break") { withAnimation(.smooth) { state.breakAt = breakTime } }
                        ClockButton(title: tx("Finish", "Kết thúc", lang), symbol: "stop.fill", time: state.clockOut, color: Theme.red) {
                            state.clockOut = "15:02"
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(tx("This week", "Tuần này", lang)).font(.headline)
                        Spacer()
                        Label(tx("Employer also records", "Chủ cũng ghi", lang), systemImage: "person.2.fill")
                            .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    }
                    WeekBars(owner: me.ownerHours, mine: me.selfHours,
                             plannedDay: me.planned?.day, plannedHours: me.planned?.hours ?? 0,
                             labels: Rules.dayLabels(lang))
                }
                .glassCard()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle(tx("Hours", "Giờ làm", lang))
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
    @State private var text = ""
    private var lang: Lang { state.workerLang }
    private var categories: [(String, String)] {[
        ("creditcard.fill", tx("Pay", "Lương", lang)), ("house.fill", tx("Housing", "Chỗ ở", lang)),
        ("cross.case.fill", tx("Health", "Sức khỏe", lang)), ("exclamationmark.triangle.fill", tx("Safety", "An toàn", lang)),
        ("briefcase.fill", tx("Work", "Công việc", lang)), ("ellipsis", tx("Other", "Khác", lang))
    ]}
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
                        Text(tx("Your employer can't see this", "Chủ không xem được", lang))
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
                .glassCard()

                Button {
                    withAnimation(.smooth) { state.helpSent = true }
                } label: {
                    Label(state.helpSent ? tx("Sent · {t}", "Đã gửi · {t}", lang, ["t": "18:20"]) : tx("Send", "Gửi", lang), systemImage: state.helpSent ? "checkmark" : "paperplane.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .disabled(state.helpSent)

                HStack(spacing: 12) {
                    Button { state.route = .payslip(state.me, lang) } label: {
                        SquareTile(symbol: "doc.text.fill", title: tx("Payslip", "Phiếu lương", lang), color: Theme.blue)
                    }
                    Button { state.route = .interpreter(state.me) } label: {
                        SquareTile(symbol: "phone.fill", title: tx("Interpreter", "Phiên dịch", lang), color: Theme.accent)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle(tx("Help", "Trợ giúp", lang))
        .onAppear { if text.isEmpty { text = tx("The heater in my room has been broken for 3 days.", "Máy sưởi trong phòng ở bị hỏng 3 ngày rồi.", lang) } }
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


/// 이해 확인: 안전 항목 하나를 그림으로 묻는다
struct QuizCard: View {
    @Environment(AppState.self) private var state
    var body: some View {
        let q = Talk.quiz(state.workerSite)
        let lang = state.workerLang
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checklist.checked").foregroundStyle(Theme.blue)
                Text(tx("Quick check", "Kiểm tra nhanh", lang)).font(.caption.weight(.bold)).foregroundStyle(Theme.blue)
            }
            Text(lang == .vi ? q.vi : L.t(q.en, lang)).font(.title3.weight(.bold))
            HStack(spacing: 10) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { i, o in
                    Button { pick(o) } label: {
                        VStack(spacing: 10) {
                            Pictogram(symbol: o.symbol, color: Theme.blue, size: 58)
                            Text(lang == .vi ? o.vi : L.t(o.en, lang)).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, minHeight: 140)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 22, style: .continuous))
                    .demo("quiz.\(i)") { pick(o) }
                }
            }
            if state.quiz == .missed {
                Label(tx("Not quite. Check again or call an interpreter.", "Chưa đúng. Hãy xem lại hoặc gọi phiên dịch.", lang),
                      systemImage: "arrow.uturn.backward.circle.fill")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.orange)
            }
        }
        .glassCard(radius: 26, tint: Theme.blue, padding: 16)
    }

    private func pick(_ o: QuizOption) {
        withAnimation(.smooth) { state.quiz = o.correct ? .passed : .missed }
    }
}
