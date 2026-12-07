import Foundation

// MARK: - 체류자격과 시간제취업 한도 (2026년 법무부 매뉴얼 기준 시연값, 실제 판단은 1345 확인)

struct Visa: Hashable {
    let code: String
    let ko: String
    let detail: String
    /// 평일(월~금) 주당 한도. nil 이면 평일 한도 없음
    let weekdayLimit: Double?
    /// 주 전체 한도. nil 이면 없음
    let weeklyLimit: Double?
    /// 근무처별 시간제취업 허가가 필요한 자격인지
    let needsPermit: Bool

    static func studentBachelor(year: Int, topik: Int) -> Visa {
        let met = (year <= 2 && topik >= 3) || (year >= 3 && topik >= 4)
        return Visa(code: "D-2", ko: "유학", detail: "학사 \(year)학년 · TOPIK \(topik)급",
                    weekdayLimit: met ? 25 : nil, weeklyLimit: met ? nil : 10, needsPermit: true)
    }
    static let language = Visa(code: "D-4", ko: "어학연수", detail: "어학당 · TOPIK 2급",
                               weekdayLimit: nil, weeklyLimit: 20, needsPermit: true)
    static let marriage = Visa(code: "F-6", ko: "결혼이민", detail: "취업 제한 없음",
                               weekdayLimit: nil, weeklyLimit: nil, needsPermit: false)
    static let compatriot = Visa(code: "F-4", ko: "재외동포", detail: "단순노무 일부 제한",
                                 weekdayLimit: nil, weeklyLimit: nil, needsPermit: false)
    static let seasonal = Visa(code: "E-8", ko: "계절근로", detail: "배정 농가에서만 근무",
                               weekdayLimit: nil, weeklyLimit: nil, needsPermit: false)
    static let eps = Visa(code: "E-9", ko: "고용허가", detail: "허가 사업장에서만 근무",
                          weekdayLimit: nil, weeklyLimit: nil, needsPermit: false)
}

enum PermitState: Hashable {
    case notNeeded
    case ok(until: String)
    case wrongPlace(String)
    case expiring(String)

    var isProblem: Bool {
        if case .wrongPlace = self { return true }
        return false
    }
}

enum AckState: Hashable { case pending, understood, confused }

struct Worker: Identifiable, Hashable {
    let id: String
    let name: String
    let nameLocal: String
    let country: String
    let lang: Lang
    let visa: Visa
    let permit: PermitState
    /// 월~일 사장님 기록
    let ownerHours: [Double]
    /// 월~일 본인 기록
    let selfHours: [Double]
    var ack: AckState
    /// 이번 주 남은 예정 근무(시간)와 요일 index
    let planned: (day: Int, hours: Double)?
    let monthlyContractHours: Double?

    static func == (a: Worker, b: Worker) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

struct HourLimitStatus {
    let used: Double
    let limit: Double
    let planned: Double
    let scope: String   // "평일" or "주간"
    var projected: Double { used + planned }
    var willExceed: Bool { projected > limit }
    var ratio: Double { min(used / limit, 1.0) }
}

enum Rules {
    static let minimumWage = 10_320      // 2026년 최저임금(원/시간)
    static let days = ["월", "화", "수", "목", "금", "토", "일"]
    static let daysVi = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]
    static func dayLabels(_ lang: Lang) -> [String] {
        let en = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return lang == .vi ? daysVi : en.map { L.t($0, lang) }
    }

    static func total(_ h: [Double]) -> Double { h.reduce(0, +) }

    static func limitStatus(_ w: Worker) -> HourLimitStatus? {
        let base = zip(w.ownerHours, w.selfHours).map { max($0, $1) }
        if let lim = w.visa.weekdayLimit {
            let used = base.prefix(5).reduce(0, +)
            let planned = (w.planned.map { $0.day < 5 ? $0.hours : 0 }) ?? 0
            return HourLimitStatus(used: used, limit: lim, planned: planned, scope: "평일")
        }
        if let lim = w.visa.weeklyLimit {
            let used = base.reduce(0, +)
            return HourLimitStatus(used: used, limit: lim, planned: w.planned?.hours ?? 0, scope: "주간")
        }
        return nil
    }

    static func mismatchDays(_ w: Worker) -> [Int] {
        zip(w.ownerHours, w.selfHours).enumerated().compactMap { i, p in p.0 != p.1 ? i : nil }
    }

    /// 주 15시간 이상이면 주휴수당 (근로기준법 제55조, 1주 40시간 상한으로 비례)
    static func weeklyHolidayPay(weeklyHours: Double) -> Int {
        guard weeklyHours >= 15 else { return 0 }
        return Int((min(weeklyHours, 40) / 40 * 8 * Double(minimumWage)).rounded())
    }

    static func won(_ v: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return (f.string(from: NSNumber(value: v)) ?? "\(v)") + "원"
    }

    static func hours(_ h: Double) -> String {
        h == h.rounded() ? "\(Int(h))" : String(format: "%.1f", h)
    }
}

// MARK: - 확인할 일

enum AttentionLevel: Int { case red = 0, orange = 1, blue = 2 }

struct Attention: Identifiable {
    let id = UUID()
    let worker: Worker
    let level: AttentionLevel
    let title: String
    let detail: String
    let action: String
    let kind: Kind
    enum Kind { case permit, limit, mismatch, confused }

    var symbol: String {
        switch kind {
        case .permit: return "xmark.seal.fill"
        case .limit: return "hourglass"
        case .mismatch: return "clock.badge.exclamationmark.fill"
        case .confused: return "questionmark.bubble.fill"
        }
    }
}

enum AttentionBuilder {
    static func build(_ workers: [Worker]) -> [Attention] {
        var out: [Attention] = []
        for w in workers {
            if case .wrongPlace(let place) = w.permit {
                out.append(Attention(worker: w, level: .red, title: "허가 근무처가 달라요",
                                     detail: place,
                                     action: "확인", kind: .permit))
            }
            if let s = Rules.limitStatus(w), s.willExceed {
                let dayName = w.planned.map { Rules.days[$0.day] } ?? ""
                out.append(Attention(worker: w, level: .orange,
                                     title: "허가 시간 초과 예정",
                                     detail: "\(s.scope) \(Rules.hours(s.used))/\(Rules.hours(s.limit))h · \(dayName) +\(Rules.hours(s.planned))h",
                                     action: "조정", kind: .limit))
            }
            let mm = Rules.mismatchDays(w)
            if !mm.isEmpty {
                let d = mm.map { Rules.days[$0] }.joined(separator: "·")
                let diff = Rules.total(w.selfHours) - Rules.total(w.ownerHours)
                out.append(Attention(worker: w, level: .orange, title: "근무 기록이 달라요",
                                     detail: "\(d) · 본인 기록 \(diff > 0 ? "+" : "-")\(Rules.hours(abs(diff)))h",
                                     action: "맞추기", kind: .mismatch))
            }
            if w.ack == .confused {
                out.append(Attention(worker: w, level: .blue, title: "할 일을 이해 못 했어요",
                                     detail: "\"모르겠음\" · 통역사 대기 중",
                                     action: "통역", kind: .confused))
            }
        }
        return out.sorted { $0.level.rawValue < $1.level.rawValue }
    }
}
