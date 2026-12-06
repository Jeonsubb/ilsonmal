import SwiftUI

struct SheetHost: View {
    let route: SheetRoute
    var body: some View {
        NavigationStack {
            switch route {
            case .permit(let w): PermitSheet(worker: w)
            case .payslip(let w, let lang): PayslipSheet(worker: w, startLang: lang)
            case .interpreter(let w): InterpreterSheet(worker: w)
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
    }
}

// MARK: - 고용 전 확인

struct CheckItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let ok: Bool?
}

struct PermitSheet: View {
    let worker: Worker

    private var items: [CheckItem] {
        let v = worker.visa
        var out = [CheckItem(title: "체류자격", value: "\(v.code) \(v.ko) · \(v.detail)", ok: true)]
        if v.needsPermit {
            switch worker.permit {
            case .ok(let until):
                out.append(CheckItem(title: "시간제취업 허가 근무처", value: "모아식당 (우리 가게)", ok: true))
                out.append(CheckItem(title: "허가 기간", value: "\(until)까지", ok: true))
            case .wrongPlace(let p):
                out.append(CheckItem(title: "시간제취업 허가 근무처", value: p, ok: false))
                out.append(CheckItem(title: "허가 기간", value: "2027.01.31까지", ok: true))
            default: break
            }
            if let w = v.weekdayLimit {
                out.append(CheckItem(title: "허용 시간", value: "평일 주 \(Int(w))시간 · 주말·방학 제한 없음", ok: true))
            } else if let w = v.weeklyLimit {
                out.append(CheckItem(title: "허용 시간", value: "주말·방학 포함 주 \(Int(w))시간", ok: true))
            }
            out.append(CheckItem(title: "업종", value: "음식점 가능 · 제조·건설·배달은 원칙적으로 불가", ok: true))
        } else {
            out.append(CheckItem(title: "근무처 제한", value: v.detail, ok: true))
        }
        return out
    }

    private var blocked: Bool { worker.permit.isProblem }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Avatar(worker: worker, size: 50)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(worker.name).font(.title2.bold())
                        Text("\(worker.nameLocal) · \(worker.country)").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 4)

                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { i, it in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: it.ok == false ? "xmark.circle.fill" : "checkmark.circle.fill")
                                .foregroundStyle(it.ok == false ? Theme.red : Theme.accent)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(it.title).font(.footnote).foregroundStyle(.secondary)
                                Text(it.value).font(.body.weight(.medium))
                                    .foregroundStyle(it.ok == false ? Theme.red : .primary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 10)
                        if i < items.count - 1 { Divider().opacity(0.5) }
                    }
                }
                .glassCard()

                if blocked {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("근무 시작 전에 근무처 변경 허가가 필요해요", systemImage: "hand.raised.fill")
                            .font(.headline).foregroundStyle(Theme.red)
                        Text("다른 가게 허가로 우리 가게에서 일하면 사장님도 출입국관리법 위반이 돼요. 근로자가 하이코리아에서 근무처 변경 허가를 받은 뒤 시작해 주세요.")
                            .font(.subheadline)
                        Text("처리 약 10일 · 문의 1345 (외국인종합안내센터)")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .glassCard(tint: Theme.red)
                } else {
                    Label("지금 조건으로 근무할 수 있어요", systemImage: "checkmark.seal.fill")
                        .font(.headline).foregroundStyle(Theme.accent)
                        .glassCard(tint: Theme.accent)
                }

                Text("2026년 법무부 체류민원 매뉴얼 기준 안내예요. 실제 허가 여부는 관할 출입국·외국인관서에서 확인해요.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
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

    init(worker: Worker, startLang: Lang?) {
        self.worker = worker
        _lang = State(initialValue: startLang)
    }

    private var weekly: Double { Rules.total(worker.ownerHours) + (worker.planned?.hours ?? 0) }
    private var weeklyConfirmed: Double { worker.visa.weekdayLimit.map { min(weekly, $0) } ?? weekly }
    private var monthHours: Double { weeklyConfirmed * 4 }
    private var base: Int { Int(monthHours * Double(Rules.minimumWage)) }
    private var holiday: Int { Rules.weeklyHolidayPay(weeklyHours: weeklyConfirmed) * 4 }
    private var diff: Double { Rules.total(worker.selfHours) - Rules.total(worker.ownerHours) }

    private func t(_ ko: String, _ vi: String, _ en: String) -> String {
        guard let lang else { return ko }
        return lang == .vi ? vi : en
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Picker("언어", selection: $lang) {
                    Text("한국어").tag(Lang?.none)
                    Text(worker.lang.native).tag(Lang?.some(worker.lang))
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 4) {
                    Text(t("2026년 11월 임금명세서 (초안)", "Phiếu lương tháng 11/2026 (bản nháp)", "Payslip, Nov 2026 (draft)"))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(worker.name + " · " + worker.nameLocal).font(.title2.bold())
                    Text(Rules.won(base + holiday))
                        .font(.system(size: 36, weight: .bold)).monospacedDigit()
                        .padding(.top, 4)
                }
                .padding(.horizontal, 4)

                VStack(spacing: 0) {
                    PayRow(title: t("기본급", "Lương cơ bản", "Base pay"),
                           basis: "\(Rules.hours(monthHours))" + t("시간 × ", " giờ × ", " h × ") + Rules.won(Rules.minimumWage),
                           amount: Rules.won(base))
                    Divider().opacity(0.5)
                    PayRow(title: t("주휴수당", "Phụ cấp ngày nghỉ tuần", "Weekly holiday pay"),
                           basis: t("주 15시간 이상 · 4주", "Từ 15 giờ/tuần · 4 tuần", "15h+ per week · 4 weeks"),
                           amount: Rules.won(holiday))
                    Divider().opacity(0.5)
                    PayRow(title: t("공제", "Khấu trừ", "Deductions"),
                           basis: t("소득세 등 (확정 시 계산)", "Thuế (tính khi chốt)", "Tax (calculated when final)"),
                           amount: "–")
                }
                .glassCard()

                if diff != 0 {
                    Label(t("근로자 기록과 \(Rules.hours(abs(diff)))시간 차이 · 양쪽 확인 후 확정",
                            "Khác \(Rules.hours(abs(diff))) giờ so với ghi chép của bạn · chốt sau khi hai bên xác nhận",
                            "\(Rules.hours(abs(diff)))h differs from your record · finalized after both confirm"),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.orange)
                        .glassCard(radius: 18, tint: Theme.orange, padding: 12)
                }

                Button {
                } label: {
                    Text(t("양쪽 확인 후 보내기", "Xác nhận và gửi", "Confirm and send"))
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)

                Text(t("근로기준법 제48조에 따라 임금명세서를 교부해야 해요. 한국어본과 근로자 언어본을 함께 보내요. 시급은 2026년 최저임금 기준 예시예요.",
                       "Theo Luật Lao động Hàn Quốc, chủ phải đưa phiếu lương. Bạn nhận cả bản tiếng Hàn và tiếng Việt.",
                       "Employers must give a payslip under Korean labor law. You get both Korean and English versions."))
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle(t("임금명세서", "Phiếu lương", "Payslip"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

struct PayRow: View {
    let title: String
    let basis: String
    let amount: String
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium))
                Text(basis).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            Text(amount).font(.body.weight(.semibold)).monospacedDigit()
        }
        .padding(.vertical, 10)
    }
}

// MARK: - 통역 연결

struct InterpreterSheet: View {
    let worker: Worker
    @State private var connected: Interpreter?
    @State private var seconds = 180

    private var list: [Interpreter] { DemoData.interpreters.filter { $0.lang == worker.lang } }
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(worker.name)님이 \"모르겠음\"을 눌렀어요").font(.title3.bold())
                    Text("같은 언어를 쓰는 지역 통역사와 3분 통화로 바로 이어 드려요.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)

                if let c = connected {
                    VStack(spacing: 10) {
                        Image(systemName: "phone.connection.fill")
                            .font(.system(size: 34)).foregroundStyle(Theme.accent)
                            .frame(width: 76, height: 76)
                            .glassEffect(.regular.tint(Theme.accent.opacity(0.18)), in: .circle)
                        Text("\(c.name) 통역사와 연결됨").font(.headline)
                        Text(String(format: "%d:%02d 남음", seconds / 60, seconds % 60))
                            .font(.system(size: 34, weight: .bold)).monospacedDigit()
                        Text("사장님 · \(worker.name) · 통역사 3자 통화").font(.footnote).foregroundStyle(.secondary)
                        Button("통화 끝내기") { connected = nil; seconds = 180 }
                            .buttonStyle(.glass)
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard()
                    .onReceive(timer) { _ in if seconds > 0 { seconds -= 1 } }
                } else {
                    VStack(spacing: 10) {
                        ForEach(list) { it in
                            HStack(spacing: 12) {
                                Image(systemName: "person.wave.2.fill")
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: 42, height: 42)
                                    .glassEffect(.regular.tint(Theme.accent.opacity(0.12)), in: .circle)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(it.name).font(.headline)
                                    Text("\(it.lang.ko) · \(it.intro)").font(.footnote).foregroundStyle(.secondary)
                                    Text(it.area + (it.available ? " · 지금 가능" : "")).font(.caption).foregroundStyle(Theme.accent)
                                }
                                Spacer()
                                Button("연결") { withAnimation(.smooth) { connected = it } }
                                    .buttonStyle(.glassProminent)
                                    .controlSize(.small)
                            }
                            .glassCard(radius: 22, padding: 14)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("통역사는 지역 결혼이민자 중 교육을 받은 분들이에요. 건당 수당을 받아요.")
                    Text("연결이 안 되면 외국인력상담센터 1577-0071, 외국인종합안내센터 1345")
                }
                .font(.footnote).foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("통역 연결")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}
