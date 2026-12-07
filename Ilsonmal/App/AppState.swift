import SwiftUI
import Observation

enum Role: String { case none, owner, worker, agency }
enum OwnerTab: String { case today, compose, chat, hours, people }
enum WorkerTab: String { case today, chat, clock, help }
enum QuizState { case none, asking, passed, missed }

enum SheetRoute: Identifiable {
    case permit(Worker)
    case payslip(Worker, Lang?)
    case interpreter(Worker)
    case settings
    case notifications
    case workerProfile
    case invite

    var id: String {
        switch self {
        case .settings: return "settings"
        case .notifications: return "notifications"
        case .workerProfile: return "workerProfile"
        case .invite: return "invite"
        case .permit(let w): return "permit-\(w.id)"
        case .payslip(let w, _): return "payslip-\(w.id)"
        case .interpreter(let w): return "interp-\(w.id)"
        }
    }
}

@Observable
final class AppState {
    var role: Role = .none
    /// 사장님: 가입(업종·휴대폰 인증·일터 정보·약관·초대)을 마친 뒤 true
    var ownerReady = false
    /// 근로자: 초대 코드로 일터에 합류한 뒤 true
    var workerJoined = false
    /// 기관: 기관 계정으로 로그인한 뒤 true
    var agencyIn = false
    var phone = ""
    var storeName: String? = nil
    /// 근로자 화면 언어 (첫 화면 언어 메뉴·가입 때 고른 언어)
    var workerLang: Lang = .vi
    /// 첫 화면에서 고른 언어. nil 이면 한국어
    var uiLang: Lang? = nil

    var ownerTab: OwnerTab = .today
    var workerTab: WorkerTab = .today
    var workplace: Workplace = .shop {
        didSet { composeText = site.sample; card = nil; sentAt = nil; chats = Talk.seed(site) }
    }
    /// 근로자가 합류한 일터
    var workerSite: Workplace = .farm {
        didSet { workerChat = Talk.seed(DemoData.site(workerSite))[me.id] ?? [] }
    }
    var composeText: String = DemoData.shop.sample
    var card: WorkCard? = nil
    var sentAt: String? = nil
    var route: SheetRoute? = nil
    var faceToFace = false
    var chatWith: String? = nil
    var chats: [String: [ChatMessage]] = Talk.seed(DemoData.shop)
    var workerChat: [ChatMessage] = Talk.seed(DemoData.farm)["f1"] ?? []

    // 근로자 화면 상태
    var workerAck: AckState = .pending
    var quiz: QuizState = .none
    var clockIn: String? = nil
    var breakAt: String? = nil
    var clockOut: String? = nil
    var helpSent = false

    var site: Site { DemoData.site(workplace) }
    var mySite: Site { DemoData.site(workerSite) }
    var displayName: String { storeName ?? site.name }
    var attentions: [Attention] { AttentionBuilder.build(site.workers) }

    /// 근로자 화면에서 보는 사람 (합류한 일터의 첫 근로자)
    var me: Worker { DemoData.site(workerSite).workers[0] }

    func makeCard() { card = CardParser.parse(composeText, site: site) }

    func send(to workerID: String, ko: String, vi: String, en: String, fromOwner: Bool, urgent: Bool = false) {
        var t: [Lang: String] = [:]
        for l in Lang.allCases { t[l] = l == .vi ? vi : L.t(en, l) }
        send(to: workerID, ko: ko, texts: t, fromOwner: fromOwner, urgent: urgent)
    }

    func send(to workerID: String, ko: String, texts: [Lang: String], fromOwner: Bool, urgent: Bool = false) {
        let now = Self.clock()
        let m = ChatMessage(fromOwner: fromOwner, ko: ko, texts: texts, time: now, urgent: urgent)
        chats[workerID, default: []].append(m)
        if workerID == me.id && (workplace == workerSite || !fromOwner) { workerChat.append(m) }
    }

    static func clock() -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: .now)
    }

    func logout() {
        route = nil
        role = .none
        ownerReady = false
        workerJoined = false
        agencyIn = false
        ownerTab = .today
        workerTab = .today
        quiz = .none
        workerAck = .pending
        storeName = nil
        Session.clear()
    }

    func save() { Session.save(self) }
    func worker(_ id: String) -> Worker? {
        Workplace.allCases.flatMap { DemoData.site($0).workers }.first { $0.id == id }
    }

    /// 시연·캡처용: 실행 인자로 첫 화면을 정한다. 예) -role owner -tab compose -workplace farm
    static func fromLaunchArguments() -> AppState {
        let s = AppState()
        let d = UserDefaults.standard
        if let w = d.string(forKey: "workplace"), let wp = Workplace(rawValue: w) { s.workplace = wp }
        if let w = d.string(forKey: "workerSite"), let wp = Workplace(rawValue: w) { s.workerSite = wp }
        if let l = d.string(forKey: "wlang"), let lang = Lang(rawValue: l) { s.workerLang = lang }
        if let l = d.string(forKey: "uilang"), let lang = Lang(rawValue: l) { s.uiLang = lang; s.workerLang = lang }
        if let r = d.string(forKey: "role"), let role = Role(rawValue: r) {
            s.role = role
            let onboard = d.string(forKey: "onboard") == "1"
            s.ownerReady = role == .owner && !onboard
            s.workerJoined = role == .worker && !onboard
            s.agencyIn = role == .agency && !onboard
        } else if d.string(forKey: "autoplay") == nil && d.string(forKey: "fresh") != "1" {
            Session.restore(into: s)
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
            if a == "verified" { s.workerAck = .understood; s.quiz = .passed }
            if a == "quiz" { s.quiz = .asking }
        }
        if let c = d.string(forKey: "chat") { s.chatWith = c }
        if d.string(forKey: "face") == "1" { s.faceToFace = true }
        if d.string(forKey: "clock") == "1" {
            s.clockIn = s.workerSite == .shop ? "10:58" : "06:02"; s.breakAt = s.workerSite == .shop ? "14:30" : "12:00"
        }
        if d.string(forKey: "help") == "sent" { s.helpSent = true }
        if let sh = d.string(forKey: "sheet") {
            let parts = sh.split(separator: ":").map(String.init)
            switch sh {
            case "settings": s.route = .settings
            case "notifications": s.route = .notifications
            case "profile": s.route = .workerProfile
            case "invite": s.route = .invite
            default: break
            }
            if parts.count == 2, let w = s.worker(parts[1]) {
                switch parts[0] {
                case "permit": s.route = .permit(w)
                case "payslip": s.route = .payslip(w, s.role == .worker ? s.workerLang : nil)
                case "interpreter": s.route = .interpreter(w)
                default: break
                }
            }
        }
        return s
    }
}

/// 로그인 유지 (기기 안에 저장)
enum Session {
    private static let d = UserDefaults.standard
    static func save(_ s: AppState) {
        d.set(s.role.rawValue, forKey: "session.role")
        d.set(s.ownerReady, forKey: "session.ownerReady")
        d.set(s.workerJoined, forKey: "session.workerJoined")
        d.set(s.agencyIn, forKey: "session.agencyIn")
        d.set(s.workplace.rawValue, forKey: "session.workplace")
        d.set(s.workerSite.rawValue, forKey: "session.workerSite")
        d.set(s.storeName, forKey: "session.storeName")
        d.set(s.phone, forKey: "session.phone")
        d.set(s.workerLang.rawValue, forKey: "session.workerLang")
    }
    static func restore(into s: AppState) {
        guard let r = d.string(forKey: "session.role"), let role = Role(rawValue: r), role != .none else { return }
        if let w = d.string(forKey: "session.workplace"), let wp = Workplace(rawValue: w) { s.workplace = wp }
        if let w = d.string(forKey: "session.workerSite"), let wp = Workplace(rawValue: w) { s.workerSite = wp }
        s.role = role
        s.ownerReady = d.bool(forKey: "session.ownerReady")
        s.workerJoined = d.bool(forKey: "session.workerJoined")
        s.agencyIn = d.bool(forKey: "session.agencyIn")
        s.storeName = d.string(forKey: "session.storeName")
        s.phone = d.string(forKey: "session.phone") ?? ""
        if let l = d.string(forKey: "session.workerLang"), let lang = Lang(rawValue: l) { s.workerLang = lang }
    }
    static func clear() {
        for k in ["role", "ownerReady", "workerJoined", "agencyIn", "workplace", "workerSite", "storeName", "phone", "workerLang"] {
            d.removeObject(forKey: "session." + k)
        }
    }
}
