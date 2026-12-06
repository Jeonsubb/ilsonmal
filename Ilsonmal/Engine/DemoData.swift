import Foundation

struct Site {
    let workplace: Workplace
    let name: String
    let place: String
    let workers: [Worker]
    let sample: String
    let unknownSample: String
    var category: String = ""
    var owner: String = ""
    var bizNo: String = ""
    var templates: [(title: String, symbol: String, text: String)] = []
    /// 근로자 초대 코드
    var inviteCode: String = ""
    /// 모호한 지시를 바꿔 쓸 문장 예시
    var coach: [String] = []
    /// 오늘의 현장 알림 (예: 폭염)
    var alert: (symbol: String, ko: String, vi: String, en: String)? = nil
    var shortName: String { String(name.prefix(2)) }
}

struct Grievance: Identifiable {
    let id = UUID()
    let who: String
    let site: String
    let lang: Lang
    let original: String
    let summary: String
    let category: String
    let urgent: Bool
    let time: String
}

struct Interpreter: Identifiable {
    let id = UUID()
    let name: String
    let lang: Lang
    let intro: String
    let area: String
    let available: Bool
}

/// 시연용 가상 데이터. 실제 사람·가게와 관계없음.
enum DemoData {
    static let shop = Site(
        workplace: .shop,
        name: "모아식당",
        place: "서울 동대문구 회기동",
        workers: [
            Worker(id: "s1", name: "쩐 티 B", nameLocal: "Trần Thị B", country: "베트남", lang: .vi,
                   visa: .studentBachelor(year: 2, topik: 3), permit: .ok(until: "2027.02.28"),
                   ownerHours: [5.5, 5.5, 6, 5, 0, 0, 0], selfHours: [5.5, 5.5, 6, 5, 0, 0, 0],
                   ack: .understood, planned: (4, 4), monthlyContractHours: 96),
            Worker(id: "s2", name: "응우옌 반 A", nameLocal: "Nguyễn Văn A", country: "베트남", lang: .vi,
                   visa: .studentBachelor(year: 3, topik: 4), permit: .ok(until: "2027.02.28"),
                   ownerHours: [4, 4, 0, 4, 0, 0, 0], selfHours: [5, 4, 0, 4, 0, 0, 0],
                   ack: .understood, planned: (4, 4), monthlyContractHours: 70),
            Worker(id: "s3", name: "라흐몬", nameLocal: "Rakhmon", country: "우즈베키스탄", lang: .en,
                   visa: .language, permit: .wrongPlace("카페 온도 (서울 성북구)"),
                   ownerHours: [0, 3, 0, 3, 0, 0, 0], selfHours: [0, 3, 0, 3, 0, 0, 0],
                   ack: .pending, planned: nil, monthlyContractHours: nil),
            Worker(id: "s4", name: "마리아", nameLocal: "Maria Santos", country: "필리핀", lang: .en,
                   visa: .marriage, permit: .notNeeded,
                   ownerHours: [6, 6, 6, 6, 0, 0, 0], selfHours: [6, 6, 6, 6, 0, 0, 0],
                   ack: .confused, planned: nil, monthlyContractHours: 120)
        ],
        sample: "오픈 전에 홀 테이블 닦고 주방에서 양파 손질해. 점심엔 서빙하고 3시까지 설거지. 바닥 젖으면 미끄러우니까 조심하고 뜨거운 그릇은 장갑 끼고 들어.",
        unknownSample: "잔반은 대충 알아서 처리해놔.",
        category: "한식 음식점", owner: "박지현", bizNo: "409-12-*****",
        templates: [
            ("오픈 준비", "sunrise.fill", "오픈 전에 홀 테이블 닦고 주방에서 양파 손질해. 점심엔 서빙하고 3시까지 설거지. 바닥 젖으면 미끄러우니까 조심하고 뜨거운 그릇은 장갑 끼고 들어."),
            ("포장 많은 날", "takeoutbag.and.cup.and.straw.fill", "점심엔 포장 주문 포장하고 카운터에서 계산해. 뜨거운 국물 조심해."),
            ("마감 정리", "moon.stars.fill", "마감 때 홀 테이블 닦고 주방 청소해. 칼 조심하고 손 씻어.")
        ],
        inviteCode: "MS2731",
        coach: ["마감 때 남은 음식은 음식물 쓰레기통에 버려. 손 씻어.",
                "점심 끝나면 남은 음식은 음식물 쓰레기통에 버려."]
    )

    static let farm = Site(
        workplace: .farm,
        name: "푸른들농원",
        place: "충북 괴산군 불정면",
        workers: [
            Worker(id: "f1", name: "응우옌 반 C", nameLocal: "Nguyễn Văn C", country: "베트남", lang: .vi,
                   visa: .seasonal, permit: .notNeeded,
                   ownerHours: [8, 8, 8, 8, 0, 0, 0], selfHours: [9, 9, 9, 9, 0, 0, 0],
                   ack: .understood, planned: nil, monthlyContractHours: 209),
            Worker(id: "f2", name: "레 반 D", nameLocal: "Lê Văn D", country: "베트남", lang: .vi,
                   visa: .seasonal, permit: .notNeeded,
                   ownerHours: [9, 9, 9, 9, 0, 0, 0], selfHours: [9, 9, 9, 9, 0, 0, 0],
                   ack: .confused, planned: nil, monthlyContractHours: 209),
            Worker(id: "f3", name: "조이", nameLocal: "Joy Reyes", country: "필리핀", lang: .en,
                   visa: .seasonal, permit: .notNeeded,
                   ownerHours: [9, 9, 9, 9, 0, 0, 0], selfHours: [9, 9, 9, 9, 0, 0, 0],
                   ack: .understood, planned: nil, monthlyContractHours: 209)
        ],
        sample: "아침에는 3번 밭에서 고추 따고 상한 건 따로 빼놔. 장갑 꼭 끼고 물 자주 마셔. 점심 먹고는 창고에서 고추 선별하고 5시까지 해.",
        unknownSample: "넝쿨은 대충 걷어서 한쪽에 쌓아놔.",
        category: "고추·배추 농가", owner: "김영수", bizNo: "농업경영체 ****-1187",
        templates: [
            ("오전 수확", "basket.fill", "아침에는 3번 밭에서 고추 따고 상한 건 따로 빼놔. 장갑 꼭 끼고 물 자주 마셔. 점심 먹고는 창고에서 고추 선별하고 5시까지 해."),
            ("선별·포장", "shippingbox.fill", "오후엔 선별장에서 고추 선별하고 박스 포장해. 물 자주 마셔."),
            ("폭염 날", "sun.max.fill", "아침에만 2번 밭에서 배추 수확하고 오후엔 창고에서 포장해. 그늘에서 쉬고 물 자주 마셔.")
        ],
        inviteCode: "GS4821",
        coach: ["점심 먹고 2번 밭에서 고추 줄기를 뽑아. 뽑은 줄기는 창고 앞에 모아 둬. 장갑 꼭 껴.",
                "점심 먹고 빈 박스는 창고 앞에 모아 둬."],
        alert: ("sun.max.trianglebadge.exclamationmark.fill", "폭염주의보 34° · 12–15시 밭일 쉬기",
                "Nắng nóng 34° · Nghỉ làm ngoài ruộng 12–15 giờ", "Heat alert 34° · No field work 12–3 p.m.")
    )

    static let factory = Site(
        workplace: .factory,
        name: "한결정밀",
        place: "경기 안산시 단원구",
        workers: [
            Worker(id: "p1", name: "팜 반 E", nameLocal: "Phạm Văn E", country: "베트남", lang: .vi,
                   visa: .eps, permit: .notNeeded,
                   ownerHours: [9, 9, 9, 9, 0, 0, 0], selfHours: [9, 9, 9, 9, 0, 0, 0],
                   ack: .understood, planned: nil, monthlyContractHours: 209),
            Worker(id: "p2", name: "수닐", nameLocal: "Sunil Thapa", country: "네팔", lang: .en,
                   visa: .eps, permit: .notNeeded,
                   ownerHours: [9, 9, 9, 9, 0, 0, 0], selfHours: [10, 10, 9, 9, 0, 0, 0],
                   ack: .confused, planned: nil, monthlyContractHours: 209),
            Worker(id: "p3", name: "알렉세이", nameLocal: "Aleksei Kim", country: "우즈베키스탄", lang: .en,
                   visa: .compatriot, permit: .notNeeded,
                   ownerHours: [8, 8, 8, 8, 0, 0, 0], selfHours: [8, 8, 8, 8, 0, 0, 0],
                   ack: .understood, planned: nil, monthlyContractHours: 209)
        ],
        sample: "아침 조회 끝나면 2번 라인에서 부품 조립하고 점심 먹고는 출하장에서 박스 포장해. 지게차 다니니까 통로 조심하고 안전화 꼭 신어.",
        unknownSample: "자투리는 대충 모아서 한쪽에 둬.",
        category: "금속 부품 제조", owner: "이정호", bizNo: "411-81-*****",
        templates: [
            ("라인 작업", "wrench.and.screwdriver.fill", "아침 조회 끝나면 2번 라인에서 부품 조립하고 점심 먹고는 출하장에서 박스 포장해. 지게차 다니니까 통로 조심하고 안전화 꼭 신어."),
            ("출하 준비", "shippingbox.fill", "오후엔 출하장에서 완제품 검사하고 박스 포장해. 안전모 쓰고 지게차 조심해."),
            ("마감 정리", "moon.stars.fill", "마감 때 1번 라인 정리하고 자재 창고로 옮겨. 장갑 끼고 해.")
        ],
        inviteCode: "HJ5096",
        coach: ["마감 때 남은 자재는 창고로 옮겨. 장갑 끼고 해."]
    )

    static func site(_ w: Workplace) -> Site {
        switch w {
        case .shop: return shop
        case .farm: return farm
        case .factory: return factory
        }
    }

    static let interpreters: [Interpreter] = [
        Interpreter(name: "응우옌 티 하", lang: .vi, intro: "결혼이민 12년 · 통번역 자격", area: "충북 청주", available: true),
        Interpreter(name: "레 티 투", lang: .vi, intro: "결혼이민 9년 · 가족센터 통역", area: "경기 안산", available: true),
        Interpreter(name: "로즈 마리", lang: .en, intro: "결혼이민 10년 · 영어·타갈로그", area: "서울 동대문구", available: true)
    ]

    static let grievances: [Grievance] = [
        Grievance(who: "응우옌 반 C", site: "푸른들농원 · 불정면", lang: .vi,
                  original: "Tháng này tôi làm 9 tiếng mỗi ngày nhưng bảng lương chỉ tính 8 tiếng.",
                  summary: "이번 달 하루 9시간씩 일했는데 명세서에는 8시간만 계산됐다고 함",
                  category: "임금", urgent: false, time: "오늘 18:20"),
        Grievance(who: "레 티 F", site: "햇살농장 · 청천면", lang: .vi,
                  original: "Chủ bảo chúng tôi vào ruộng ngay sau khi phun thuốc.",
                  summary: "농약을 친 밭에 바로 들어가라고 했다고 함",
                  category: "안전", urgent: true, time: "오늘 07:55"),
        Grievance(who: "조이", site: "푸른들농원 · 불정면", lang: .en,
                  original: "The heater in our room has not worked for three days.",
                  summary: "숙소 난방기가 사흘째 고장",
                  category: "숙소", urgent: true, time: "어제 21:05"),
        Grievance(who: "다니엘", site: "산막이농원 · 칠성면", lang: .en,
                  original: "Can I change my day off from Monday to Sunday?",
                  summary: "쉬는 날을 월요일에서 일요일로 바꿀 수 있는지 문의",
                  category: "근무 문의", urgent: false, time: "어제 15:40")
    ]
}
