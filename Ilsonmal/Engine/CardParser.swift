import Foundation

/// 작업 카드의 한 줄 (시간대 · 장소 · 대상 · 작업 · 마감 시각)
struct CardStep: Identifiable, Hashable {
    let id = UUID()
    var when: When
    var place: PlaceTerm?
    var object: ObjectTerm?
    var task: TaskTerm
    var taskKo: String
    var until: String?
    var symbol: String = "checklist"

    func line(_ lang: Lang) -> String {
        let t = task.text(lang, object: object)
        var s = t
        if let place {
            let p = place.text(lang)
            if lang.placeFirst {
                // 장소가 앞에 오면 문장 첫 글자를 장소에 맞춘다 (우즈베크어·몽골어 등)
                let tl = t.prefix(1).lowercased() + t.dropFirst()
                s = p.prefix(1).uppercased() + p.dropFirst() + " " + tl
            } else {
                s = "\(t) \(p)"
            }
        }
        if let until {
            let u = lang == .vi ? "(đến {n} giờ)" : L.t("(until {n}:00)", lang)
            s += " " + u.replacingOccurrences(of: "{n}", with: until)
        }
        return s
    }

    var koLine: String {
        var parts: [String] = []
        if let place { parts.append(place.ko + place.particle) }
        if let object { parts.append(object.ko) }
        parts.append(taskKo)
        var s = parts.joined(separator: " ")
        if let until { s += " (\(until)시까지)" }
        return s
    }

    static func == (a: CardStep, b: CardStep) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

struct WorkCard: Hashable {
    var source: String
    var steps: [CardStep]
    var cautions: [Phrase]
    var unknown: [String]
    /// "대충", "알아서"처럼 번역해도 뜻이 전해지지 않는 말
    var vague: [String] = []

    var isSendable: Bool { !steps.isEmpty && unknown.isEmpty && vague.isEmpty }
}

enum CardParser {
    static let vagueWords = ["대충", "알아서", "적당히", "대강", "그거", "저거", "거기", "후딱"]

    /// 일터 알림(폭염 등)이 있으면 관련 안전 안내를 카드에 붙인다
    static func parse(_ text: String, site: Site) -> WorkCard {
        var c = parse(text, workplace: site.workplace)
        if site.alert != nil {
            for p in Glossary.commonCautions where p.pattern.hasPrefix("물") || p.pattern == "그늘" {
                if !c.cautions.contains(p.phrase) { c.cautions.append(p.phrase) }
            }
        }
        return c
    }

    private static func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    private static func firstGroup(_ text: String, _ pattern: String) -> [String]? {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = text as NSString
        guard let m = re.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return (0..<m.numberOfRanges).map { i in
            let r = m.range(at: i)
            return r.location == NSNotFound ? "" : ns.substring(with: r)
        }
    }

    static func detectWhen(_ s: String) -> When? {
        if matches(s, "오픈|열기\\s*전") { return .beforeOpen }
        if matches(s, "마감") { return .closing }
        if matches(s, "점심\\s*(먹고|후|이후|끝나|지나)|오후") { return .afternoon }
        if matches(s, "점심") { return .lunch }
        if matches(s, "아침|오전") { return .morning }
        if matches(s, "저녁") { return .evening }
        return nil
    }

    static func detectPlace(_ s: String, _ g: Glossary) -> PlaceTerm? {
        if let m = firstGroup(s, "(\\d+)\\s*번\\s*(하우스|밭|라인|테이블)") {
            let n = m[1], kind = m[2]
            switch kind {
            case "하우스": return PlaceTerm(key: kind, ko: "\(n)번 하우스", vi: "ở nhà kính số {n}", en: "in greenhouse {n}", n: n)
            case "밭": return PlaceTerm(key: kind, ko: "\(n)번 밭", vi: "ở ruộng số {n}", en: "in field {n}", n: n)
            case "라인": return PlaceTerm(key: kind, ko: "\(n)번 라인", vi: "ở dây chuyền số {n}", en: "on line {n}", n: n)
            default: return PlaceTerm(key: kind, ko: "\(n)번 테이블", vi: "ở bàn số {n}", en: "at table {n}", n: n)
            }
        }
        return g.places.first { s.contains($0.key) }
    }

    static func detectObject(_ s: String, _ g: Glossary) -> ObjectTerm? {
        var best: (ObjectTerm, Int)? = nil
        for o in g.objects {
            for k in o.keys where s.contains(k) {
                if best == nil || k.count > best!.1 { best = (o, k.count) }
            }
        }
        return best?.0
    }

    /// 한국어 지시문을 업종 용어집으로 정리한 작업 카드로 바꾼다.
    /// 용어집에 없는 표현은 번역하지 않고 unknown 으로 돌려 보내기 전에 다시 묻는다.
    static func parse(_ text: String, workplace: Workplace) -> WorkCard {
        let g = Glossary.of(workplace)
        var t = text.replacingOccurrences(of: "그리고", with: "|")
        if let re = try? NSRegularExpression(pattern: "(하|따|끼|씻|먹|닦|우|기|놓|캐|빼|쓰|입|주|내|해)고\\s+") {
            t = re.stringByReplacingMatches(in: t, range: NSRange(location: 0, length: (t as NSString).length), withTemplate: "$1고|")
        }
        let segments = t.components(separatedBy: CharacterSet(charactersIn: ".!?\n,|"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var steps: [CardStep] = []
        var cautions: [Phrase] = []
        var unknown: [String] = []
        var context: When = .none
        var lastObject: ObjectTerm? = nil

        for seg in segments {
            let when = detectWhen(seg)
            if let when { context = when }
            let until = firstGroup(seg, "(\\d+)\\s*시\\s*까지")?[1]
            let place = detectPlace(seg, g)
            var object = detectObject(seg, g)
            let task = g.tasks.first { matches(seg, $0.pattern) }
            let segCautions = g.cautions.filter { matches(seg, $0.pattern) }.map { $0.phrase }

            if let task {
                if object == nil && task.needsObject { object = lastObject }
                if let object { lastObject = object }
                steps.append(CardStep(when: context, place: place, object: task.needsObject ? object : nil,
                                      task: task, taskKo: task.ko, until: until, symbol: task.symbol))
            } else if let until, !steps.isEmpty {
                steps[steps.count - 1].until = until
            }
            for c in segCautions where !cautions.contains(c) { cautions.append(c) }

            let letters = seg.replacingOccurrences(of: " ", with: "")
            if task == nil && segCautions.isEmpty && until == nil && when == nil && letters.count >= 3 {
                unknown.append(seg)
            }
        }
        let vague = CardParser.vagueWords.filter { text.contains($0) }
        return WorkCard(source: text, steps: steps, cautions: cautions, unknown: unknown, vague: vague)
    }
}
