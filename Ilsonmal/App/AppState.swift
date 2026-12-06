import SwiftUI
import Observation

enum Role: String { case none, owner, worker, agency }
enum OwnerTab: String { case today, compose, hours, people }
enum WorkerTab: String { case today, clock, help }

enum SheetRoute: Identifiable {
    case permit(Worker)
    case payslip(Worker, Lang?)
    case interpreter(Worker)
    case settings
    case notifications
    case workerProfile

    var id: String {
        switch self {
        case .settings: return "settings"
        case .notifications: return "notifications"
        case .workerProfile: return "workerProfile"
        case .permit(let w): return "permit-\(w.id)"
        case .payslip(let w, _): return "payslip-\(w.id)"
        case .interpreter(let w): return "interp-\(w.id)"
        }
    }
}

@Observable
final class AppState {
    var role: Role = .none
    /// 사장님 가입 때 업종을 고른 뒤 true
    var ownerReady = false
    var ownerTab: OwnerTab = .today
    var workerTab: WorkerTab = .today
    var workplace: Workplace = .shop {
        didSet { composeText = site.sample; card = nil; sentAt = nil }
    }
    var composeText: String = DemoData.shop.sample
    var card: WorkCard? = nil
    var sentAt: String? = nil
    var route: SheetRoute? = nil

    // 근로자 화면 상태
    var workerAck: AckState = .pending
    var clockIn: String? = nil
    var breakAt: String? = nil
    var clockOut: String? = nil
    var helpSent = false

    var site: Site { DemoData.site(workplace) }
    var attentions: [Attention] { AttentionBuilder.build(site.workers) }

    /// 근로자 화면에서 보는 사람 (가게: 쩐 티 B)
    var me: Worker { DemoData.shop.workers[0] }

    func makeCard() { card = CardParser.parse(composeText, workplace: workplace) }

    func logout() {
        route = nil
        role = .none
        ownerReady = false
        ownerTab = .today
        workerTab = .today
    }

    func worker(_ id: String) -> Worker? {
        Workplace.allCases.flatMap { DemoData.site($0).workers }.first { $0.id == id }
    }

    /// 시연·캡처용: 실행 인자로 첫 화면을 정한다. 예) -role owner -tab compose -workplace farm
    static func fromLaunchArguments() -> AppState {
        let s = AppState()
        let d = UserDefaults.standard
        if let w = d.string(forKey: "workplace"), let wp = Workplace(rawValue: w) { s.workplace = wp }
        if let r = d.string(forKey: "role"), let role = Role(rawValue: r) {
            s.role = role
            s.ownerReady = role == .owner && d.string(forKey: "onboard") != "1"
        }
        if let t = d.string(forKey: "tab") {
            if let ot = OwnerTab(rawValue: t) { s.ownerTab = ot }
            if let wt = WorkerTab(rawValue: t) { s.workerTab = wt }
        }
        switch d.string(forKey: "compose") {
        case "sample": s.composeText = s.site.sample; s.makeCard()
        case "unknown": s.composeText = s.site.unknownSample; s.makeCard()
        case "sent": s.composeText = s.site.sample; s.makeCard(); s.sentAt = "09:12"
        default: break
        }
        if let a = d.string(forKey: "ack") {
            s.workerAck = a == "confused" ? .confused : (a == "understood" ? .understood : .pending)
        }
        if d.string(forKey: "clock") == "1" { s.clockIn = "10:58"; s.breakAt = "14:30" }
        if d.string(forKey: "help") == "sent" { s.helpSent = true }
        if let sh = d.string(forKey: "sheet") {
            let parts = sh.split(separator: ":").map(String.init)
            switch sh {
            case "settings": s.route = .settings
            case "notifications": s.route = .notifications
            case "profile": s.route = .workerProfile
            default: break
            }
            if parts.count == 2, let w = s.worker(parts[1]) {
                switch parts[0] {
                case "permit": s.route = .permit(w)
                case "payslip": s.route = .payslip(w, s.role == .worker ? .vi : nil)
                case "interpreter": s.route = .interpreter(w)
                default: break
                }
            }
        }
        return s
    }
}
