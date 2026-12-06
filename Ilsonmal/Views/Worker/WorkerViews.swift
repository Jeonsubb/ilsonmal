import SwiftUI
import AVFoundation

struct WorkerTabs: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        TabView(selection: $state.workerTab) {
            Tab("Hôm nay", systemImage: "sun.max", value: WorkerTab.today) {
                NavigationStack { WorkerTodayView() }
            }
            Tab("Giờ làm", systemImage: "clock", value: WorkerTab.clock) {
                NavigationStack { WorkerClockView() }
            }
            Tab("Trợ giúp", systemImage: "questionmark.bubble", value: WorkerTab.help) {
                NavigationStack { WorkerHelpView() }
            }
        }
        .sheet(item: $state.route) { route in SheetHost(route: route) }
    }
}

/// 한국어 보조 설명 (심사·시연용으로 근로자 화면 아래에 작게 표시)
struct KoHint: View {
    let text: String
    var body: some View {
        Text(text).font(.caption).foregroundStyle(.secondary)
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
                VStack(alignment: .leading, spacing: 4) {
                    Text("Xin chào, \(me.nameLocal)").font(.largeTitle.bold())
                    Text("Moa Restaurant · Thứ Sáu").font(.subheadline).foregroundStyle(.secondary)
                    KoHint(text: "근로자 화면 · 베트남어")
                }
                .padding(.horizontal, 4)

                if let s = Rules.limitStatus(me), s.willExceed {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Tuần này: \(Rules.hours(s.used))/\(Rules.hours(s.limit)) giờ (ngày thường)", systemImage: "hourglass")
                            .font(.headline).foregroundStyle(Theme.orange)
                        Text("Nếu làm thêm \(Rules.hours(s.planned)) giờ hôm nay, bạn sẽ vượt số giờ được phép. Chủ quán đã được báo.")
                            .font(.subheadline)
                        KoHint(text: "이번 주 평일 \(Rules.hours(s.used))/\(Rules.hours(s.limit))시간 · 오늘 예정대로 하면 허가 시간 초과 (사장님께도 알림)")
                    }
                    .glassCard(tint: Theme.orange)
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Từ chủ quán · 09:12").font(.subheadline).foregroundStyle(.secondary)
                        Spacer()
                        Chip(text: "Tiếng Việt", color: Theme.accent)
                    }
                    ForEach(Array(card.steps.enumerated()), id: \.element.id) { i, step in
                        StepRow(index: i + 1, step: step, lang: .vi, showKorean: showKorean)
                        if i < card.steps.count - 1 { Divider().opacity(0.5) }
                    }
                    CautionBox(cautions: card.cautions, lang: .vi, showKorean: showKorean)
                    HStack(spacing: 10) {
                        Button {
                            let text = card.steps.map { $0.line(.vi) }.joined(separator: ". ")
                                + ". " + card.cautions.map { $0.vi }.joined(separator: ". ")
                            Speaker.shared.speak(text, voice: "vi-VN")
                        } label: {
                            Label("Nghe đọc", systemImage: "speaker.wave.2.fill").frame(maxWidth: .infinity)
                        }
                        Button {
                            withAnimation(.smooth) { showKorean.toggle() }
                        } label: {
                            Label(showKorean ? "Ẩn tiếng Hàn" : "Xem tiếng Hàn", systemImage: "character.book.closed")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.glass)
                }
                .glassCard()

                AckButtons()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .toolbar { ToolbarItem(placement: .topBarTrailing) { RoleSwitchButton() } }
    }
}

struct AckButtons: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(spacing: 10) {
            switch state.workerAck {
            case .understood:
                Label("Đã báo chủ quán: Tôi hiểu rồi", systemImage: "checkmark.circle.fill")
                    .font(.headline).foregroundStyle(Theme.accent)
                    .glassCard(radius: 20, tint: Theme.accent, padding: 14)
            case .confused:
                VStack(alignment: .leading, spacing: 4) {
                    Label("Đang kết nối phiên dịch viên tiếng Việt", systemImage: "phone.connection.fill")
                        .font(.headline).foregroundStyle(Theme.blue)
                    KoHint(text: "베트남어 통역사와 연결 중 · 사장님에게도 알렸어요")
                }
                .glassCard(radius: 20, tint: Theme.blue, padding: 14)
            case .pending:
                EmptyView()
            }
            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        withAnimation(.smooth) { state.workerAck = .understood }
                    } label: {
                        Text("Tôi hiểu rồi").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                    }
                    .buttonStyle(.glassProminent)
                    Button {
                        withAnimation(.smooth) { state.workerAck = .confused }
                        state.route = .interpreter(state.me)
                    } label: {
                        Text("Tôi chưa hiểu").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                    }
                    .buttonStyle(.glass)
                }
                .controlSize(.large)
            }
            KoHint(text: "이해함 / 모르겠음 · 모르겠음을 누르면 통역사와 바로 연결")
        }
    }
}

struct WorkerClockView: View {
    @Environment(AppState.self) private var state
    private var me: Worker { state.me }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let s = Rules.limitStatus(me) {
                    HStack(spacing: 18) {
                        ZStack {
                            Circle().stroke(Color.primary.opacity(0.08), lineWidth: 12)
                            Circle().trim(from: 0, to: s.ratio)
                                .stroke(s.willExceed ? Theme.orange : Theme.accent,
                                        style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            VStack(spacing: 0) {
                                Text(Rules.hours(s.used)).font(.system(size: 34, weight: .bold)).monospacedDigit()
                                Text("/ \(Rules.hours(s.limit)) giờ").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 120, height: 120)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Giờ làm ngày thường tuần này").font(.headline)
                            Text("Giấy phép: tối đa \(Rules.hours(s.limit)) giờ (T2–T6). Cuối tuần không giới hạn.")
                                .font(.subheadline).foregroundStyle(.secondary)
                            KoHint(text: "평일 허가 시간 \(Rules.hours(s.limit))시간 중 \(Rules.hours(s.used))시간")
                        }
                    }
                    .glassCard()
                }

                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        ClockButton(title: "Bắt đầu", ko: "출근", symbol: "arrow.right.circle.fill", time: state.clockIn) {
                            state.clockIn = "10:58"
                        }
                        ClockButton(title: "Nghỉ", ko: "휴게", symbol: "cup.and.saucer.fill", time: state.breakAt) {
                            state.breakAt = "14:30"
                        }
                        ClockButton(title: "Kết thúc", ko: "퇴근", symbol: "arrow.left.circle.fill", time: state.clockOut) {
                            state.clockOut = "15:02"
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Tuần này").font(.headline)
                    DayGrid(owner: me.ownerHours, mine: me.selfHours, mismatch: Set(Rules.mismatchDays(me)),
                            plannedDay: me.planned?.day, labels: Rules.daysVi, ownerLabel: "Chủ", mineLabel: "Tôi")
                    Text("Chủ quán cũng ghi giờ làm. Nếu khác nhau, cả hai bên đều được báo trước khi tính lương.")
                        .font(.footnote).foregroundStyle(.secondary)
                    KoHint(text: "사장님도 근무시간을 기록해요. 다르면 명세서 전에 양쪽에 알려요.")
                }
                .glassCard()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .navigationTitle("Giờ làm")
    }
}

struct ClockButton: View {
    let title: String
    let ko: String
    let symbol: String
    let time: String?
    let action: () -> Void

    var body: some View {
        Button {
            withAnimation(.smooth) { action() }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: time == nil ? symbol : "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(time == nil ? Theme.accent : Color.secondary)
                Text(title).font(.headline).foregroundStyle(.primary)
                Text(time ?? ko).font(.caption).foregroundStyle(.secondary).monospacedDigit()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 22))
        .disabled(time != nil)
    }
}

struct WorkerHelpView: View {
    @Environment(AppState.self) private var state
    @State private var category = "Lương"
    @State private var text = "Tôi có được nhận phụ cấp ngày nghỉ hằng tuần không?"
    private let categories = ["Lương", "Chỗ ở", "Sức khỏe", "Công việc", "Khác"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Cần giúp đỡ? Viết bằng tiếng Việt").font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { c in
                                let on = c == category
                                Button(c) { category = c }
                                    .font(.subheadline.weight(on ? .semibold : .regular))
                                    .foregroundStyle(on ? Color.white : Color.primary)
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .buttonStyle(.plain)
                                    .glassEffect(on ? .regular.tint(Theme.accent).interactive() : .regular.interactive(), in: .capsule)
                            }
                        }
                        .padding(2)
                    }
                    TextEditor(text: $text)
                        .frame(minHeight: 90)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Color.primary.opacity(0.04), in: .rect(cornerRadius: 14))
                    Label("Chủ quán không xem được nội dung này. Người phụ trách sẽ trả lời bằng tiếng Việt.",
                          systemImage: "lock.fill")
                        .font(.footnote).foregroundStyle(.secondary)
                    KoHint(text: "사장님에게는 보이지 않아요. 시군·지원센터 담당자가 베트남어로 답해요.")
                    if state.helpSent {
                        Label("Đã gửi · 18:20", systemImage: "checkmark.circle.fill")
                            .font(.headline).foregroundStyle(Theme.accent)
                    } else {
                        Button {
                            withAnimation(.smooth) { state.helpSent = true }
                        } label: {
                            Text("Gửi cho người phụ trách").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                    }
                }
                .glassCard()

                Button { state.route = .payslip(state.me, .vi) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.text.fill").font(.title2).foregroundStyle(Theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Phiếu lương của tôi").font(.headline)
                            Text("Tháng 11/2026 · tiếng Việt và tiếng Hàn").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                    .glassCard()
                }
                .buttonStyle(.plain)

                Button { state.route = .interpreter(state.me) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "phone.fill").font(.title2).foregroundStyle(Theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Gọi phiên dịch viên").font(.headline)
                            Text("Người Việt sống ở Gwangju · 3 phút").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                    .glassCard()
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .navigationTitle("Trợ giúp")
    }
}
