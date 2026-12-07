import SwiftUI

struct SheetHost: View {
    let route: SheetRoute
    var body: some View {
        NavigationStack {
            switch route {
            case .permit(let w): PermitSheet(worker: w)
            case .payslip(let w, let lang): PayslipSheet(worker: w, startLang: lang)
            case .interpreter(let w): InterpreterSheet(worker: w)
            case .settings: SettingsSheet()
            case .notifications: NotificationsSheet()
            case .workerProfile: WorkerProfileSheet()
            case .invite: InviteSheet()
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.clear)
    }
}

struct CloseButton: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Button { dismiss() } label: { Image(systemName: "xmark") }
            .demo("close") { dismiss() }
    }
}

// MARK: - 고용 전 확인

struct CheckItem: Identifiable {
    let id = UUID()
    let symbol: String
    let title: String
    let value: String
    let ok: Bool
}

struct PermitSheet: View {
    let worker: Worker

    private var items: [CheckItem] {
        let v = worker.visa
        var out = [CheckItem(symbol: "person.text.rectangle.fill", title: "체류자격", value: "\(v.code) \(v.ko)", ok: true)]
        if v.needsPermit {
            switch worker.permit {
            case .ok(let until):
                out.append(CheckItem(symbol: "storefront.fill", title: "허가 근무처", value: "우리 가게", ok: true))
                out.append(CheckItem(symbol: "calendar", title: "허가 기간", value: "~ \(until)", ok: true))
            case .wrongPlace(let p):
                out.append(CheckItem(symbol: "storefront.fill", title: "허가 근무처", value: p, ok: false))
                out.append(CheckItem(symbol: "calendar", title: "허가 기간", value: "~ 2027.01.31", ok: true))
            default: break
            }
            if let w = v.weekdayLimit {
                out.append(CheckItem(symbol: "hourglass", title: "허용 시간", value: "평일 주 \(Int(w))시간", ok: true))
            } else if let w = v.weeklyLimit {
                out.append(CheckItem(symbol: "hourglass", title: "허용 시간", value: "주 \(Int(w))시간", ok: true))
            }
            out.append(CheckItem(symbol: "fork.knife", title: "업종", value: "음식점 가능", ok: true))
        } else {
            out.append(CheckItem(symbol: "mappin.and.ellipse", title: "근무처", value: v.detail, ok: true))
        }
        return out
    }

    private var blocked: Bool { worker.permit.isProblem }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    Avatar(worker: worker, size: 64, state: blocked ? .problem : .ok)
                    Text(worker.name).font(.title2.bold())
                    Text("\(worker.nameLocal) · \(worker.country)").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.top, 4)

                HStack(spacing: 14) {
                    Pictogram(symbol: blocked ? "hand.raised.fill" : "checkmark.seal.fill",
                              color: blocked ? Theme.red : Theme.accent, size: 52)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(blocked ? "아직 일하면 안 돼요" : "일해도 돼요")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(blocked ? Theme.red : Theme.accent)
                        Text(blocked ? "근무처 변경 허가 먼저 · 약 10일" : "허가 시간 안에서 근무")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .glassCard(tint: blocked ? Theme.red : Theme.accent)

                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { i, it in
                        HStack(spacing: 14) {
                            Image(systemName: it.symbol)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(it.ok ? Theme.accent : Theme.red)
                                .frame(width: 28)
                            Text(it.title).font(.subheadline).foregroundStyle(.secondary)
                            Spacer()
                            Text(it.value).font(.subheadline.weight(.semibold))
                                .foregroundStyle(it.ok ? .primary : Theme.red)
                                .multilineTextAlignment(.trailing)
                            Image(systemName: it.ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(it.ok ? Theme.accent : Theme.red)
                        }
                        .padding(.vertical, 12)
                        if i < items.count - 1 { Divider().opacity(0.4) }
                    }
                }
                .glassCard()

                HStack(spacing: 10) {
                    Button {} label: { Label("하이코리아", systemImage: "safari").frame(maxWidth: .infinity) }
                    Button {} label: { Label("1345 전화", systemImage: "phone.fill").frame(maxWidth: .infinity) }
                }
                .buttonStyle(.glass)
                .controlSize(.large)

                Text("2026년 법무부 매뉴얼 기준 · 최종 판단은 출입국·외국인관서")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("고용 전 확인")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

// MARK: - 임금명세서 초안

struct PayslipSheet: View {
    let worker: Worker
    @State private var lang: Lang?

    /// 명세서를 옮길 근로자 언어 (근로자가 열면 그 사람이 고른 화면 언어)
    private let local: Lang

    init(worker: Worker, startLang: Lang?) {
        self.worker = worker
        self.local = startLang ?? worker.lang
        _lang = State(initialValue: startLang)
    }

    private var weekly: Double { Rules.total(worker.ownerHours) + (worker.planned?.hours ?? 0) }
    private var weeklyConfirmed: Double { worker.visa.weekdayLimit.map { min(weekly, $0) } ?? weekly }
    private var monthHours: Double { weeklyConfirmed * 4 }
    private var base: Int { Int(monthHours * Double(Rules.minimumWage)) }
    /// 농업(계절근로)은 근로기준법 제63조로 주휴 규정이 적용되지 않는다
    private var agri: Bool { worker.visa.code == "E-8" }
    private var holiday: Int { agri ? 0 : Rules.weeklyHolidayPay(weeklyHours: weeklyConfirmed) * 4 }
    private var diff: Double { Rules.total(worker.selfHours) - Rules.total(worker.ownerHours) }

    private func t(_ ko: String, _ vi: String, _ en: String) -> String {
        guard let lang else { return ko }
        return lang == .vi ? vi : L.t(en, lang)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("언어", selection: $lang) {
                    Text("한국어").tag(Lang?.none)
                    Text(local.native).tag(Lang?.some(local))
                }
                .pickerStyle(.segmented)
                .demo("pay.lang") { withAnimation(.smooth) { lang = local } }

                VStack(spacing: 6) {
                    Avatar(worker: worker, size: 52)
                    Text(worker.name).font(.headline)
                    Text(t("2026년 11월", "Tháng 11/2026", "Nov 2026")).font(.subheadline).foregroundStyle(.secondary)
                    Text(Rules.won(base + holiday))
                        .font(.system(size: 40, weight: .heavy)).monospacedDigit()
                        .padding(.top, 2)
                    Chip(text: t("초안 · 양쪽 확인 전", "Bản nháp", "Draft"), color: Theme.orange, symbol: "pencil")
                }
                .frame(maxWidth: .infinity)
                .glassCard()

                VStack(spacing: 0) {
                    PayRow(symbol: "clock.fill", color: Theme.accent,
                           title: t("기본급", "Lương cơ bản", "Base pay"),
                           basis: "\(Rules.hours(monthHours))h × \(Rules.won(Rules.minimumWage))",
                           amount: Rules.won(base))
                    Divider().opacity(0.4)
                    PayRow(symbol: "calendar.badge.plus", color: Theme.blue,
                           title: t("주휴수당", "Phụ cấp nghỉ tuần", "Weekly holiday pay"),
                           basis: agri ? t("농업 · 근로기준법 제63조 적용 제외", "Nông nghiệp · không áp dụng", "Farming · not applicable")
                                       : t("주 15시간 이상 · 4주", "≥15 giờ/tuần · 4 tuần", "15h+/week · 4 weeks"),
                           amount: agri ? "–" : Rules.won(holiday))
                    Divider().opacity(0.4)
                    PayRow(symbol: "minus.circle.fill", color: Theme.gray,
                           title: t("공제", "Khấu trừ", "Deductions"),
                           basis: t("확정 시 계산", "Tính khi chốt", "When final"),
                           amount: "–")
                }
                .glassCard()

                if diff != 0 {
                    HStack(spacing: 12) {
                        Pictogram(symbol: "clock.badge.exclamationmark.fill", color: Theme.orange, size: 38)
                        Text(t("기록 차이 {h}시간 · 맞춘 뒤 확정", "Chênh {h} giờ · chốt sau khi khớp", "{h} h difference · settle first")
                               .replacingOccurrences(of: "{h}", with: Rules.hours(abs(diff))))
                            .font(.subheadline.weight(.semibold))
                        Spacer(minLength: 0)
                    }
                    .glassCard(radius: 22, tint: Theme.orange, padding: 12)
                }

                Button {} label: {
                    Label(t("양쪽 확인 후 보내기", "Xác nhận và gửi", "Confirm and send"), systemImage: "checkmark.seal.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)

                Text(t("근로기준법 제48조 · 2026년 최저임금 기준", "Luật Lao động Hàn Quốc Điều 48", "Labor Standards Act Art. 48"))
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .demoScroll("payslip")
        .screen()
        .navigationTitle(t("임금명세서", "Phiếu lương", "Payslip"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

struct PayRow: View {
    let symbol: String
    let color: Color
    let title: String
    let basis: String
    let amount: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(color).frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold))
                Text(basis).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(amount).font(.body.weight(.bold)).monospacedDigit()
        }
        .padding(.vertical, 11)
    }
}

// MARK: - 통역 연결

struct InterpreterSheet: View {
    @Environment(AppState.self) private var state
    let worker: Worker
    @State private var reason: String? = nil
    @State private var connected: Interpreter?
    @State private var ended = false
    @State private var seconds = 0

    private var list: [Interpreter] { DemoData.interpreters.filter { $0.lang == worker.lang } }
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var workplace: Workplace {
        state.site.workers.contains(worker) ? state.workplace : state.workerSite
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 3자 통화 그림
                HStack(spacing: 0) {
                    CallNode(symbol: "storefront.fill", label: "사장님", color: Theme.accent)
                    Connector(active: connected != nil)
                    CallNode(symbol: "person.wave.2.fill", label: connected?.name ?? "통역사", color: Theme.blue)
                    Connector(active: connected != nil)
                    CallNode(letter: String(worker.nameLocal.prefix(1)), label: worker.shortName, color: Theme.orange)
                }
                .padding(.top, 8)

                if ended {
                    summary
                } else if let c = connected {
                    VStack(spacing: 6) {
                        Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                            .font(.system(size: 56, weight: .heavy)).monospacedDigit()
                        Text("\(c.lang.ko) 통역 중 · \(reason ?? "일 설명")").font(.headline).foregroundStyle(Theme.blue)
                        Text("통화가 끝나면 합의한 내용을 두 언어로 정리해 대화방에 남겨요")
                            .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        Button { endCall() } label: {
                            Image(systemName: "phone.down.fill")
                                .font(.title2).foregroundStyle(.white)
                                .frame(width: 68, height: 68)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.tint(Theme.red).interactive(), in: .circle)
                        .demo("interp.end") { endCall() }
                        .padding(.top, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard()
                    .onReceive(timer) { _ in seconds += 1 }
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("무슨 일인가요?").font(.headline).padding(.horizontal, 4)
                        HStack(spacing: 8) {
                            ForEach(Talk.reasons, id: \.self) { r in
                                let on = reason == r.ko
                                Button { withAnimation(.smooth) { reason = r.ko } } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: r.symbol).font(.title3)
                                        Text(r.ko).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                                    }
                                    .foregroundStyle(on ? .white : Theme.blue)
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                                .glassEffect(on ? .regular.tint(Theme.blue).interactive() : .regular.interactive(),
                                             in: .rect(cornerRadius: 18, style: .continuous))
                                .demo("interp.reason.\(r.ko)") { withAnimation(.smooth) { reason = r.ko } }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("지금 연결할 수 있는 \(worker.lang.ko) 통역사").font(.headline)
                            Spacer()
                            Text("평균 40초").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 4)
                        ForEach(list) { it in
                            HStack(spacing: 14) {
                                ZStack(alignment: .bottomTrailing) {
                                    Pictogram(symbol: "person.wave.2.fill", color: Theme.blue, size: 50)
                                    Circle().fill(Theme.accent).frame(width: 14, height: 14)
                                        .overlay(Circle().stroke(.white, lineWidth: 2))
                                        .offset(x: 3, y: 3)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(it.name).font(.headline)
                                    Text(it.intro).font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button { connect(it) } label: {
                                    Image(systemName: "phone.fill").font(.headline).foregroundStyle(.white)
                                        .frame(width: 48, height: 48)
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.tint(Theme.accent).interactive(), in: .circle)
                                .demo(it.id == list.first?.id ? "interp.call0" : "interp.other") { connect(it) }
                            }
                            .glassCard(radius: 26, padding: 14)
                        }
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "info.circle.fill").foregroundStyle(Theme.blue)
                        Text("한국에 오래 산 결혼이민자 통역사가 전화로 함께해요. 평소 일은 번역 대화로, 임금·다침·계약처럼 중요한 이야기는 통역사와 정해요.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 6)
                }
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("통역사 연결")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }

    private var summary: some View {
        let lines = Talk.summary(workplace, reason: reason ?? "일 설명")
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("통화 요약", systemImage: "doc.text.fill").font(.headline).foregroundStyle(Theme.blue)
                Spacer()
                Text("\(seconds / 60)분 \(seconds % 60)초 · \(reason ?? "일 설명")").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { _, l in
                VStack(alignment: .leading, spacing: 4) {
                    Text("· " + l.ko).font(.subheadline.weight(.semibold))
                    Text("  " + l.local(worker.lang)).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Divider().opacity(0.4)
            Label("사장님과 \(worker.shortName) 대화방에 두 언어로 저장했어요", systemImage: "checkmark.circle.fill")
                .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
        }
        .glassCard(radius: 26, tint: Theme.blue, padding: 16)
        .transition(.opacity.combined(with: .scale(scale: 0.97)))
    }

    private func connect(_ it: Interpreter) {
        if reason == nil { reason = "일 설명" }
        withAnimation(.smooth) { connected = it }
    }

    private func endCall() {
        if seconds < 60 { seconds = 154 }
        let lines = Talk.summary(workplace, reason: reason ?? "일 설명")
        var texts: [Lang: String] = [:]
        for l in Lang.allCases { texts[l] = lines.map { $0.local(l) }.joined(separator: "\n") }
        let m = ChatMessage(fromOwner: true, ko: lines.map { $0.ko }.joined(separator: "\n"),
                            texts: texts, time: AppState.clock(), kind: .call)
        state.chats[worker.id, default: []].append(m)
        if worker.id == state.me.id { state.workerChat.append(m) }
        withAnimation(.smooth) { ended = true }
    }
}

struct CallNode: View {
    var symbol: String? = nil
    var letter: String? = nil
    let label: String
    let color: Color
    var body: some View {
        VStack(spacing: 8) {
            Group {
                if let symbol {
                    Image(systemName: symbol).font(.title2.weight(.semibold))
                } else {
                    Text(letter ?? "").font(.title2.weight(.bold))
                }
            }
            .foregroundStyle(color)
            .frame(width: 64, height: 64)
            .glassEffect(.regular.tint(color.opacity(0.15)), in: .circle)
            Text(label).font(.caption.weight(.semibold)).lineLimit(1)
        }
        .frame(width: 92)
    }
}

struct Connector: View {
    let active: Bool
    var body: some View {
        Capsule()
            .fill(active ? Theme.accent : Color.primary.opacity(0.15))
            .frame(height: 3)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 24)
    }
}
