import Foundation

// MARK: - 번역 대화

struct ChatMessage: Identifiable, Hashable {
    enum Kind: Hashable { case text, card(String), call }
    let id = UUID()
    let fromOwner: Bool
    let ko: String
    /// 언어별 문장
    let texts: [Lang: String]
    let time: String
    var kind: Kind = .text
    var urgent = false

    init(fromOwner: Bool, ko: String, texts: [Lang: String], time: String, kind: Kind = .text, urgent: Bool = false) {
        self.fromOwner = fromOwner; self.ko = ko; self.texts = texts; self.time = time; self.kind = kind; self.urgent = urgent
    }

    /// 영어 문장을 열쇠로 모든 언어를 채운다
    init(fromOwner: Bool, ko: String, vi: String, en: String, time: String, kind: Kind = .text, urgent: Bool = false) {
        var t: [Lang: String] = [:]
        for l in Lang.allCases { t[l] = l == .vi ? vi : L.t(en, l) }
        self.init(fromOwner: fromOwner, ko: ko, texts: t, time: time, kind: kind, urgent: urgent)
    }

    func local(_ lang: Lang) -> String { texts[lang] ?? texts[.en] ?? ko }
    static func == (a: ChatMessage, b: ChatMessage) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

/// 자주 쓰는 말. 정해 둔 문장이라 번역이 틀리지 않는다.
struct QuickPhrase: Hashable {
    let symbol: String
    let ko: String
    let vi: String
    let en: String
    var urgent = false
    func local(_ lang: Lang) -> String { lang == .vi ? vi : L.t(en, lang) }
    var all: [Lang: String] { Dictionary(uniqueKeysWithValues: Lang.allCases.map { ($0, local($0)) }) }
}

enum Talk {
    static let ownerPhrases: [QuickPhrase] = [
        QuickPhrase(symbol: "hand.thumbsup.fill", ko: "잘했어요", vi: "Làm tốt lắm", en: "Good job"),
        QuickPhrase(symbol: "tortoise.fill", ko: "천천히 해도 돼요", vi: "Cứ làm từ từ", en: "Take your time"),
        QuickPhrase(symbol: "drop.fill", ko: "물 마시고 그늘에서 쉬어요", vi: "Uống nước và nghỉ trong bóng râm", en: "Drink water and rest in the shade"),
        QuickPhrase(symbol: "fork.knife", ko: "점심 먹고 해요", vi: "Ăn trưa rồi làm tiếp", en: "Have lunch first"),
        QuickPhrase(symbol: "bandage.fill", ko: "다친 데는 괜찮아요?", vi: "Chỗ bị thương có sao không?", en: "Is your injury okay?"),
        QuickPhrase(symbol: "car.fill", ko: "병원에 같이 가요", vi: "Cùng đi bệnh viện nhé", en: "Let's go to the hospital together")
    ]

    static let workerPhrases: [QuickPhrase] = [
        QuickPhrase(symbol: "checkmark.circle.fill", ko: "다 했어요", vi: "Xong rồi", en: "I'm done"),
        QuickPhrase(symbol: "questionmark.circle.fill", ko: "잘 모르겠어요", vi: "Tôi không hiểu", en: "I don't understand"),
        QuickPhrase(symbol: "cup.and.saucer.fill", ko: "잠깐 쉬어도 될까요?", vi: "Cho tôi nghỉ một chút được không?", en: "Can I take a short break?"),
        QuickPhrase(symbol: "toilet.fill", ko: "화장실 다녀올게요", vi: "Tôi đi vệ sinh", en: "I'm going to the toilet"),
        QuickPhrase(symbol: "cross.case.fill", ko: "몸이 아파요", vi: "Tôi bị mệt, không khỏe", en: "I feel sick", urgent: true),
        QuickPhrase(symbol: "bandage.fill", ko: "손을 다쳤어요", vi: "Tôi bị thương ở tay", en: "I hurt my hand", urgent: true)
    ]

    /// 사장님이 직접 쓴 문장: 자주 쓰는 말과 같으면 그대로, 아니면 할 일 카드 엔진으로 옮긴다.
    static func translateOwner(_ text: String, workplace: Workplace) -> [Lang: String]? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let p = ownerPhrases.first(where: { $0.ko == t }) { return p.all }
        if let p = extraOwner[t] {
            return Dictionary(uniqueKeysWithValues: Lang.allCases.map { ($0, $0 == .vi ? p.vi : L.t(p.en, $0)) })
        }
        let card = CardParser.parse(t, workplace: workplace)
        guard card.isSendable else { return nil }
        return Dictionary(uniqueKeysWithValues: Lang.allCases.map { l in
            (l, (card.steps.map { $0.line(l) } + card.cautions.map { $0.text(l) }).joined(separator: ". "))
        })
    }

    static let extraOwner: [String: (vi: String, en: String)] = [
        "내일은 아침 6시에 시작해요": ("Ngày mai bắt đầu lúc 6 giờ sáng", "Tomorrow we start at 6 a.m."),
        "내일은 10시에 와요": ("Ngày mai đến lúc 10 giờ nhé", "Come at 10 tomorrow")
    ]

    static func seed(_ site: Site) -> [String: [ChatMessage]] {
        var out: [String: [ChatMessage]] = [:]
        let first = site.templates.first?.title ?? "오늘 할 일"
        for (i, w) in site.workers.enumerated() {
            var m: [ChatMessage] = [
                ChatMessage(fromOwner: true, ko: "할 일 카드 · \(first)", vi: "Thẻ việc hôm nay", en: "Today's task card",
                            time: site.workplace == .shop ? "10:05" : "06:05", kind: .card(first))
            ]
            if i == 0 {
                m += [
                    ChatMessage(fromOwner: false, ko: "내일은 몇 시에 시작해요?", vi: "Ngày mai mấy giờ bắt đầu ạ?",
                                en: "What time do we start tomorrow?", time: site.workplace == .shop ? "14:40" : "10:40"),
                    ChatMessage(fromOwner: true, ko: site.workplace == .shop ? "내일은 10시에 와요" : "내일은 아침 6시에 시작해요",
                                vi: site.workplace == .shop ? "Ngày mai đến lúc 10 giờ nhé" : "Ngày mai bắt đầu lúc 6 giờ sáng",
                                en: site.workplace == .shop ? "Come at 10 tomorrow" : "Tomorrow we start at 6 a.m.",
                                time: site.workplace == .shop ? "14:41" : "10:41"),
                    ChatMessage(fromOwner: false, ko: "네, 고마워요", vi: "Vâng, cảm ơn anh", en: "Okay, thank you",
                                time: site.workplace == .shop ? "14:41" : "10:42")
                ]
            } else if w.ack == .confused {
                m.append(ChatMessage(fromOwner: false, ko: "잘 모르겠어요", vi: "Tôi không hiểu", en: "I don't understand",
                                     time: site.workplace == .shop ? "10:20" : "06:20"))
            } else {
                m.append(ChatMessage(fromOwner: false, ko: "다 했어요", vi: "Xong rồi", en: "I'm done",
                                     time: site.workplace == .shop ? "13:10" : "11:30"))
            }
            out[w.id] = m
        }
        return out
    }
}

// MARK: - 마주 보고 말하기 (시제품: 정해 둔 대화)

struct FaceLine: Hashable {
    let fromOwner: Bool
    let ko: String
    let vi: String
    let en: String
    func local(_ lang: Lang) -> String { lang == .vi ? vi : L.t(en, lang) }
}

extension Talk {
    static func faceScript(_ w: Workplace) -> [FaceLine] {
        switch w {
        case .farm:
            return [
                FaceLine(fromOwner: true, ko: "오늘은 더우니까 12시부터 3시까지는 쉬어요.",
                         vi: "Hôm nay trời nóng, từ 12 giờ đến 3 giờ hãy nghỉ.", en: "It's hot today, so rest from 12 to 3."),
                FaceLine(fromOwner: false, ko: "네. 그 시간에 창고에서 일해도 되나요?",
                         vi: "Vâng. Lúc đó chúng tôi làm trong kho được không?", en: "Okay. Can we work in the storeroom then?"),
                FaceLine(fromOwner: true, ko: "좋아요. 창고에서 고추 선별해 주세요.",
                         vi: "Được. Hãy phân loại ớt trong kho nhé.", en: "Sure. Please sort the chili peppers in the storeroom.")
            ]
        case .shop:
            return [
                FaceLine(fromOwner: true, ko: "오늘은 손님이 많아서 2시까지는 서빙만 해요.",
                         vi: "Hôm nay đông khách, đến 2 giờ chỉ phục vụ món thôi.", en: "We're busy today, so only serve food until 2."),
                FaceLine(fromOwner: false, ko: "네. 2시 넘으면 설거지하면 될까요?",
                         vi: "Vâng. Sau 2 giờ tôi rửa bát được không?", en: "Okay. Should I wash the dishes after 2?"),
                FaceLine(fromOwner: true, ko: "네, 그렇게 해 줘요.", vi: "Vâng, làm như vậy nhé.", en: "Yes, please do that.")
            ]
        case .factory:
            return [
                FaceLine(fromOwner: true, ko: "오후에는 지게차가 많이 다니니까 통로로만 다녀요.",
                         vi: "Buổi chiều nhiều xe nâng, chỉ đi trong lối đi thôi.", en: "Many forklifts move in the afternoon, so stay on the walkway."),
                FaceLine(fromOwner: false, ko: "네. 박스는 어디에 두면 돼요?",
                         vi: "Vâng. Để thùng hàng ở đâu ạ?", en: "Okay. Where should I put the boxes?"),
                FaceLine(fromOwner: true, ko: "출하장 앞에 두면 돼요.", vi: "Để trước khu xuất hàng là được.", en: "Put them in front of the shipping area.")
            ]
        }
    }
}

// MARK: - 이해 확인 (그림 문제 하나)

struct QuizOption: Hashable {
    let symbol: String
    let vi: String
    let en: String
    let correct: Bool
}

struct Quiz {
    let ko: String
    let vi: String
    let en: String
    let options: [QuizOption]
}

extension Talk {
    static func quiz(_ w: Workplace) -> Quiz {
        switch w {
        case .farm:
            return Quiz(ko: "더운 날엔 어떻게 해요?", vi: "Trời nắng nóng thì làm thế nào?", en: "What do you do on a very hot day?",
                        options: [QuizOption(symbol: "figure.walk", vi: "Làm tiếp, không nghỉ", en: "Keep working, no break", correct: false),
                                  QuizOption(symbol: "drop.fill", vi: "Uống nước, nghỉ trong bóng râm", en: "Drink water, rest in the shade", correct: true)])
        case .shop:
            return Quiz(ko: "뜨거운 그릇은 어떻게 들어요?", vi: "Bê bát nóng thế nào?", en: "How do you carry hot dishes?",
                        options: [QuizOption(symbol: "hand.raised.fill", vi: "Đeo găng tay rồi bê", en: "Wear gloves", correct: true),
                                  QuizOption(symbol: "hand.point.up.left.fill", vi: "Bê bằng tay không", en: "Bare hands", correct: false)])
        case .factory:
            return Quiz(ko: "지게차가 오면 어떻게 해요?", vi: "Xe nâng đến thì làm gì?", en: "What do you do when a forklift comes?",
                        options: [QuizOption(symbol: "arrow.left.and.right", vi: "Đi cắt ngang", en: "Cross in front", correct: false),
                                  QuizOption(symbol: "figure.walk", vi: "Đi đúng lối đi, tránh xa", en: "Stay on the walkway", correct: true)])
        }
    }
}

// MARK: - 통역사 연결: 사유와 통화 요약

struct CallReason: Hashable {
    let symbol: String
    let ko: String
}

extension Talk {
    static let reasons: [CallReason] = [
        CallReason(symbol: "list.bullet.clipboard.fill", ko: "일 설명"),
        CallReason(symbol: "wonsign.circle.fill", ko: "임금·계약"),
        CallReason(symbol: "cross.case.fill", ko: "다침·아픔"),
        CallReason(symbol: "house.fill", ko: "숙소·생활")
    ]

    static func summary(_ w: Workplace, reason: String) -> [FaceLine] {
        func l(_ ko: String, _ vi: String, _ en: String) -> FaceLine { FaceLine(fromOwner: true, ko: ko, vi: vi, en: en) }
        switch (w, reason) {
        case (.farm, "임금·계약"):
            return [l("9시간 일한 날은 명세서에 9시간으로 고쳐요", "Ngày làm 9 tiếng sẽ được sửa thành 9 tiếng trong bảng lương", "Days worked 9 hours will be corrected to 9 hours on the payslip"),
                    l("다음 주부터 근무 기록은 둘이 같이 확인해요", "Từ tuần sau, hai bên cùng kiểm tra giờ làm", "From next week, we both check the work hours together")]
        case (.farm, "일 설명"):
            return [l("상한 고추는 빨간 상자에 따로 담아요", "Ớt bị hỏng thì bỏ riêng vào thùng màu đỏ", "Put damaged peppers separately in the red box"),
                    l("선별은 5시까지 하고 창고를 정리해요", "Phân loại đến 5 giờ rồi dọn kho", "Sort until 5, then tidy the storeroom")]
        case (_, "다침·아픔"):
            return [l("오늘 오후는 쉬고 내일 아침 병원에 같이 가요", "Chiều nay nghỉ, sáng mai cùng đi bệnh viện", "Rest this afternoon, and we go to the hospital together tomorrow morning"),
                    l("치료비와 쉬는 날 처리는 사장님이 확인해요", "Chủ sẽ kiểm tra chi phí điều trị và ngày nghỉ", "The employer will check the treatment cost and days off")]
        case (_, "숙소·생활"):
            return [l("숙소 난방기는 내일 오전에 고쳐요", "Sáng mai sẽ sửa máy sưởi trong phòng", "The heater in your room will be fixed tomorrow morning"),
                    l("고칠 때까지 전기장판을 빌려줘요", "Cho mượn chăn điện đến khi sửa xong", "You can borrow an electric blanket until it is fixed")]
        case (.shop, "임금·계약"):
            return [l("주 15시간 넘는 주는 주휴수당을 줘요", "Tuần làm trên 15 tiếng sẽ có phụ cấp ngày nghỉ", "Weeks over 15 hours include weekly holiday pay"),
                    l("명세서는 매달 10일에 두 언어로 보내요", "Phiếu lương gửi bằng hai ngôn ngữ vào ngày 10 hằng tháng", "Payslips are sent in two languages on the 10th of each month")]
        default:
            return [l("오늘 할 일 순서를 다시 설명했어요", "Đã giải thích lại thứ tự công việc hôm nay", "We explained the order of today's tasks again"),
                    l("모르는 건 대화방에 바로 물어보기로 했어요", "Nếu không hiểu thì hỏi ngay trong tin nhắn", "If anything is unclear, ask right away in the chat")]
        }
    }
}
