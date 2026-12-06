import Foundation

// MARK: - 기본 타입

enum Workplace: String, CaseIterable, Identifiable {
    case shop, farm, factory
    var id: String { rawValue }

    var label: String {
        switch self {
        case .shop: return "가게"
        case .farm: return "농가"
        case .factory: return "공장"
        }
    }

    var symbol: String {
        switch self {
        case .shop: return "fork.knife"
        case .farm: return "leaf"
        case .factory: return "shippingbox"
        }
    }
}

enum Lang: String, CaseIterable, Identifiable {
    case vi, en
    var id: String { rawValue }
    var ko: String { self == .vi ? "베트남어" : "영어" }
    var native: String { self == .vi ? "Tiếng Việt" : "English" }
    var voice: String { self == .vi ? "vi-VN" : "en-US" }
}

struct Phrase: Hashable {
    let ko: String
    let vi: String
    let en: String
    var symbol: String = "exclamationmark.triangle.fill"
    func text(_ lang: Lang) -> String { lang == .vi ? vi : en }
}

struct ObjectTerm: Hashable {
    let keys: [String]
    let ko: String
    let vi: String
    let en: String
}

struct PlaceTerm: Hashable {
    let key: String
    let ko: String
    let vi: String
    let en: String
    var particle = "에서"
}

struct TaskTerm {
    let pattern: String
    let ko: String
    let needsObject: Bool
    let vi: (String?) -> String
    let en: (String?) -> String
    var symbol: String = "checklist"
}

struct CautionTerm {
    let pattern: String
    let phrase: Phrase
}

enum When: String {
    case none, beforeOpen, morning, lunch, afternoon, evening, closing

    var symbol: String {
        switch self {
        case .none: return "clock"
        case .beforeOpen, .morning: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .afternoon: return "sun.haze.fill"
        case .evening, .closing: return "sunset.fill"
        }
    }

    var phrase: Phrase? {
        switch self {
        case .none: return nil
        case .beforeOpen: return Phrase(ko: "오픈 전", vi: "Trước giờ mở cửa", en: "Before opening")
        case .morning: return Phrase(ko: "오전", vi: "Buổi sáng", en: "Morning")
        case .lunch: return Phrase(ko: "점심", vi: "Giờ trưa", en: "Lunch time")
        case .afternoon: return Phrase(ko: "오후(점심 후)", vi: "Buổi chiều (sau bữa trưa)", en: "Afternoon (after lunch)")
        case .evening: return Phrase(ko: "저녁", vi: "Buổi tối", en: "Evening")
        case .closing: return Phrase(ko: "마감", vi: "Lúc đóng cửa", en: "At closing")
        }
    }
}

// MARK: - 업종별 용어집

struct Glossary {
    let tasks: [TaskTerm]
    let objects: [ObjectTerm]
    let places: [PlaceTerm]
    let cautions: [CautionTerm]

    static func vi(_ base: String, _ obj: String?) -> String {
        guard let obj else { return base }
        return "\(base) \(obj)"
    }

    static func en(_ base: String, _ obj: String?) -> String {
        guard let obj else { return base }
        return "\(base) the \(obj)"
    }

    static let commonCautions: [CautionTerm] = [
        CautionTerm(pattern: "상한|상처|무른|물러", phrase: Phrase(ko: "상한 것은 따로", vi: "Để riêng hàng bị hỏng", en: "Keep damaged ones separate", symbol: "trash.fill")),
        CautionTerm(pattern: "장갑", phrase: Phrase(ko: "장갑 착용", vi: "Đeo găng tay", en: "Wear gloves", symbol: "hand.raised.fill")),
        CautionTerm(pattern: "물\\s*자주|물\\s*마", phrase: Phrase(ko: "물 자주 마시기", vi: "Uống nước thường xuyên", en: "Drink water often", symbol: "drop.fill")),
        CautionTerm(pattern: "그늘", phrase: Phrase(ko: "그늘에서 쉬기", vi: "Nghỉ trong bóng râm", en: "Rest in the shade", symbol: "sun.max.trianglebadge.exclamationmark")),
        CautionTerm(pattern: "미끄러|젖", phrase: Phrase(ko: "미끄럼 조심", vi: "Cẩn thận sàn trơn", en: "Careful, the floor is slippery", symbol: "figure.fall")),
        CautionTerm(pattern: "뜨거", phrase: Phrase(ko: "뜨거운 것 조심", vi: "Cẩn thận đồ nóng", en: "Careful with hot items", symbol: "flame.fill")),
        CautionTerm(pattern: "칼", phrase: Phrase(ko: "칼 조심", vi: "Cẩn thận khi dùng dao", en: "Careful with knives", symbol: "scissors")),
        CautionTerm(pattern: "손\\s*씻", phrase: Phrase(ko: "손 씻기", vi: "Rửa tay", en: "Wash your hands", symbol: "hands.sparkles.fill")),
        CautionTerm(pattern: "지게차", phrase: Phrase(ko: "지게차 조심, 통로로 다니기", vi: "Tránh xa xe nâng, đi đúng lối đi", en: "Stay clear of forklifts, use the walkway", symbol: "exclamationmark.triangle.fill")),
        CautionTerm(pattern: "안전화", phrase: Phrase(ko: "안전화 착용", vi: "Mang giày bảo hộ", en: "Wear safety shoes", symbol: "shoe.fill")),
        CautionTerm(pattern: "안전모", phrase: Phrase(ko: "안전모 착용", vi: "Đội mũ bảo hộ", en: "Wear a hard hat", symbol: "person.crop.circle.badge.exclamationmark")),
        CautionTerm(pattern: "농약", phrase: Phrase(ko: "농약 친 곳 출입 금지", vi: "Không vào khu vừa phun thuốc", en: "Stay out of sprayed areas", symbol: "nosign"))
    ]

    static let commonPlaces: [PlaceTerm] = [
        PlaceTerm(key: "창고", ko: "창고", vi: "ở kho", en: "in the storeroom"),
        PlaceTerm(key: "주방", ko: "주방", vi: "trong bếp", en: "in the kitchen"),
        PlaceTerm(key: "카운터", ko: "카운터", vi: "ở quầy", en: "at the counter"),
        PlaceTerm(key: "홀", ko: "홀", vi: "ở sảnh", en: "in the dining hall"),
        PlaceTerm(key: "출하장", ko: "출하장", vi: "ở khu xuất hàng", en: "at the shipping area"),
        PlaceTerm(key: "선별장", ko: "선별장", vi: "ở khu phân loại", en: "at the sorting area")
    ]

    static let packTask = TaskTerm(pattern: "포장|박스에\\s*담", ko: "포장", needsObject: true,
                                   vi: { vi("Đóng gói", $0) }, en: { en("Pack", $0) }, symbol: "shippingbox.fill")
    static let carryTask = TaskTerm(pattern: "운반|옮기|옮겨|날라|나르", ko: "운반", needsObject: true,
                                    vi: { vi("Chuyển", $0) }, en: { en("Carry", $0) }, symbol: "cart.fill")

    static let shop = Glossary(
        tasks: [
            TaskTerm(pattern: "서빙", ko: "서빙", needsObject: false,
                     vi: { _ in "Phục vụ món ăn" }, en: { _ in "Serve food to the tables" }, symbol: "fork.knife"),
            TaskTerm(pattern: "설거지", ko: "설거지", needsObject: false,
                     vi: { _ in "Rửa bát" }, en: { _ in "Wash the dishes" }, symbol: "drop.circle.fill"),
            TaskTerm(pattern: "손질", ko: "손질", needsObject: true,
                     vi: { vi("Sơ chế", $0) }, en: { en("Prep", $0) }, symbol: "carrot.fill"),
            TaskTerm(pattern: "청소", ko: "청소", needsObject: false,
                     vi: { _ in "Dọn dẹp" }, en: { _ in "Clean up" }, symbol: "bubbles.and.sparkles.fill"),
            TaskTerm(pattern: "닦", ko: "닦기", needsObject: true,
                     vi: { $0.map { "Lau \($0)" } ?? "Dọn dẹp" }, en: { $0.map { "Wipe the \($0)" } ?? "Clean up" }, symbol: "bubbles.and.sparkles.fill"),
            TaskTerm(pattern: "계산", ko: "계산", needsObject: false,
                     vi: { _ in "Thu ngân" }, en: { _ in "Handle payments" }, symbol: "creditcard.fill"),
            TaskTerm(pattern: "주문\\s*받", ko: "주문 받기", needsObject: false,
                     vi: { _ in "Nhận order" }, en: { _ in "Take orders" }, symbol: "list.clipboard.fill"),
            TaskTerm(pattern: "진열|재고", ko: "진열", needsObject: true,
                     vi: { vi("Sắp xếp", $0) }, en: { en("Restock", $0) }, symbol: "square.stack.3d.up.fill"),
            TaskTerm(pattern: "버려|버리고|버리", ko: "버리기", needsObject: true,
                     vi: { vi("Đổ", $0) }, en: { $0.map { "Throw away the \($0)" } ?? "Throw it away" }, symbol: "trash.fill"),
            packTask, carryTask
        ],
        objects: [
            ObjectTerm(keys: ["남은 음식", "잔반"], ko: "남은 음식", vi: "thức ăn thừa", en: "leftover food"),
            ObjectTerm(keys: ["테이블"], ko: "테이블", vi: "bàn", en: "tables"),
            ObjectTerm(keys: ["양파"], ko: "양파", vi: "hành tây", en: "onions"),
            ObjectTerm(keys: ["채소", "야채"], ko: "채소", vi: "rau", en: "vegetables"),
            ObjectTerm(keys: ["그릇"], ko: "그릇", vi: "bát đĩa", en: "dishes"),
            ObjectTerm(keys: ["음료"], ko: "음료", vi: "đồ uống", en: "drinks"),
            ObjectTerm(keys: ["진열대"], ko: "진열대", vi: "kệ hàng", en: "shelves"),
            ObjectTerm(keys: ["포장 주문", "배달"], ko: "포장 주문", vi: "đơn mang đi", en: "takeout orders")
        ],
        places: [PlaceTerm(key: "음식물 쓰레기통", ko: "음식물 쓰레기통", vi: "vào thùng rác thực phẩm", en: "into the food waste bin", particle: "에")] + commonPlaces,
        cautions: commonCautions
    )

    static let farm = Glossary(
        tasks: [
            TaskTerm(pattern: "따(?!로)|수확|캐(?!비)", ko: "수확", needsObject: true,
                     vi: { vi("Thu hoạch", $0) }, en: { en("Harvest", $0) }, symbol: "basket.fill"),
            TaskTerm(pattern: "선별|골라", ko: "선별", needsObject: true,
                     vi: { vi("Phân loại", $0) }, en: { en("Sort", $0) }, symbol: "line.3.horizontal.decrease.circle.fill"),
            TaskTerm(pattern: "제초|풀\\s*뽑|김매", ko: "제초", needsObject: false,
                     vi: { _ in "Nhổ cỏ" }, en: { _ in "Pull the weeds" }, symbol: "leaf.fill"),
            TaskTerm(pattern: "뽑아|뽑고", ko: "뽑기", needsObject: true,
                     vi: { vi("Nhổ", $0) }, en: { en("Pull out", $0) }, symbol: "leaf.arrow.triangle.circlepath"),
            TaskTerm(pattern: "모아\\s*(둬|놔|두|놓)", ko: "모아 두기", needsObject: true,
                     vi: { vi("Gom", $0) }, en: { en("Gather", $0) }, symbol: "square.stack.3d.down.right.fill"),
            TaskTerm(pattern: "정식|모종", ko: "모종 심기", needsObject: true,
                     vi: { $0.map { "Trồng cây con \($0)" } ?? "Trồng cây con" }, en: { $0.map { "Plant \($0) seedlings" } ?? "Plant seedlings" }, symbol: "camera.macro"),
            packTask, carryTask
        ],
        objects: [
            ObjectTerm(keys: ["고추 줄기", "고춧대", "줄기"], ko: "고추 줄기", vi: "thân cây ớt", en: "chili stalks"),
            ObjectTerm(keys: ["빈 박스", "빈 상자"], ko: "빈 박스", vi: "thùng rỗng", en: "empty boxes"),
            ObjectTerm(keys: ["고추"], ko: "고추", vi: "ớt", en: "chili peppers"),
            ObjectTerm(keys: ["딸기"], ko: "딸기", vi: "dâu tây", en: "strawberries"),
            ObjectTerm(keys: ["배추"], ko: "배추", vi: "cải thảo", en: "napa cabbage"),
            ObjectTerm(keys: ["양파"], ko: "양파", vi: "hành tây", en: "onions"),
            ObjectTerm(keys: ["고구마"], ko: "고구마", vi: "khoai lang", en: "sweet potatoes"),
            ObjectTerm(keys: ["마늘"], ko: "마늘", vi: "tỏi", en: "garlic"),
            ObjectTerm(keys: ["토마토"], ko: "토마토", vi: "cà chua", en: "tomatoes"),
            ObjectTerm(keys: ["사과"], ko: "사과", vi: "táo", en: "apples")
        ],
        places: [PlaceTerm(key: "창고 앞", ko: "창고 앞", vi: "trước kho", en: "in front of the storeroom", particle: "에"),
                 PlaceTerm(key: "밭 입구", ko: "밭 입구", vi: "ở đầu ruộng", en: "at the field entrance")] + commonPlaces,
        cautions: commonCautions
    )

    static let factory = Glossary(
        tasks: [
            TaskTerm(pattern: "조립", ko: "조립", needsObject: true,
                     vi: { vi("Lắp ráp", $0) }, en: { en("Assemble", $0) }, symbol: "wrench.and.screwdriver.fill"),
            TaskTerm(pattern: "검사|검수", ko: "검사", needsObject: true,
                     vi: { vi("Kiểm tra", $0) }, en: { en("Inspect", $0) }, symbol: "magnifyingglass"),
            TaskTerm(pattern: "용접", ko: "용접", needsObject: true,
                     vi: { vi("Hàn", $0) }, en: { en("Weld", $0) }, symbol: "flame.fill"),
            TaskTerm(pattern: "청소|정리", ko: "정리", needsObject: false,
                     vi: { _ in "Dọn dẹp" }, en: { _ in "Clean up" }, symbol: "bubbles.and.sparkles.fill"),
            packTask, carryTask
        ],
        objects: [
            ObjectTerm(keys: ["부품"], ko: "부품", vi: "linh kiện", en: "parts"),
            ObjectTerm(keys: ["박스", "상자"], ko: "박스", vi: "thùng hàng", en: "boxes"),
            ObjectTerm(keys: ["완제품"], ko: "완제품", vi: "thành phẩm", en: "finished products"),
            ObjectTerm(keys: ["자재"], ko: "자재", vi: "vật tư", en: "materials")
        ],
        places: commonPlaces,
        cautions: commonCautions
    )

    static func of(_ workplace: Workplace) -> Glossary {
        switch workplace {
        case .shop: return shop
        case .farm: return farm
        case .factory: return factory
        }
    }
}
