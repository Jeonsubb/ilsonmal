import Foundation

/// 근로자 언어. 고용허가제 송출국(17개국) 언어 + 영어·러시아어
enum Lang: String, CaseIterable, Identifiable, Hashable {
    case vi, en, tl, zh, th, id, km, ne, my, uz, mn, si, bn, ur, ky, tg, lo, tet, ru
    var id: String { rawValue }

    var native: String {
        switch self {
        case .vi: return "Tiếng Việt"
        case .en: return "English"
        case .tl: return "Filipino"
        case .zh: return "中文"
        case .th: return "ไทย"
        case .id: return "Bahasa Indonesia"
        case .km: return "ខ្មែរ"
        case .ne: return "नेपाली"
        case .my: return "မြန်မာ"
        case .uz: return "Oʻzbekcha"
        case .mn: return "Монгол"
        case .si: return "සිංහල"
        case .bn: return "বাংলা"
        case .ur: return "اردو"
        case .ky: return "Кыргызча"
        case .tg: return "Тоҷикӣ"
        case .lo: return "ລາວ"
        case .tet: return "Tetun"
        case .ru: return "Русский"
        }
    }

    var ko: String {
        switch self {
        case .vi: return "베트남어"
        case .en: return "영어"
        case .tl: return "필리핀어"
        case .zh: return "중국어"
        case .th: return "태국어"
        case .id: return "인도네시아어"
        case .km: return "크메르어"
        case .ne: return "네팔어"
        case .my: return "미얀마어"
        case .uz: return "우즈베크어"
        case .mn: return "몽골어"
        case .si: return "싱할라어"
        case .bn: return "벵골어"
        case .ur: return "우르두어"
        case .ky: return "키르기스어"
        case .tg: return "타지크어"
        case .lo: return "라오어"
        case .tet: return "테툼어"
        case .ru: return "러시아어"
        }
    }

    /// 주로 쓰는 나라 (한국어)
    var countries: String {
        switch self {
        case .vi: return "베트남"
        case .en: return "필리핀 · 영어권"
        case .tl: return "필리핀"
        case .zh: return "중국"
        case .th: return "태국"
        case .id: return "인도네시아"
        case .km: return "캄보디아"
        case .ne: return "네팔"
        case .my: return "미얀마"
        case .uz: return "우즈베키스탄"
        case .mn: return "몽골"
        case .si: return "스리랑카"
        case .bn: return "방글라데시"
        case .ur: return "파키스탄"
        case .ky: return "키르기스스탄"
        case .tg: return "타지키스탄"
        case .lo: return "라오스"
        case .tet: return "동티모르"
        case .ru: return "중앙아시아 · 고려인"
        }
    }

    /// 음성 읽기 언어 코드
    var voice: String {
        switch self {
        case .vi: return "vi-VN"
        case .en: return "en-US"
        case .tl: return "fil-PH"
        case .zh: return "zh-CN"
        case .th: return "th-TH"
        case .id: return "id-ID"
        case .km: return "km-KH"
        case .ne: return "ne-NP"
        case .my: return "my-MM"
        case .uz: return "uz-UZ"
        case .mn: return "mn-MN"
        case .si: return "si-LK"
        case .bn: return "bn-BD"
        case .ur: return "ur-PK"
        case .ky: return "ky-KG"
        case .tg: return "tg-TJ"
        case .lo: return "lo-LA"
        case .tet: return "pt-PT"
        case .ru: return "ru-RU"
        }
    }

    var badge: String { rawValue == "tet" ? "TET" : rawValue.uppercased() }
    /// 오른쪽에서 왼쪽으로 쓰는 글
    var rtl: Bool { self == .ur }
    /// 장소를 동사 앞에 두는 말 (작업 카드 어순)
    var placeFirst: Bool { [.zh, .ne, .my, .uz, .mn, .si, .bn, .ur, .ky, .tg].contains(self) }
}

/// 번역 표. 영어 문장을 열쇠로, 언어별 문장을 담는다 (Resources/l10n.json).
enum L {
    static var table: [String: [String: String]] = load()

    static func load() -> [String: [String: String]] {
        var url = Bundle.main.url(forResource: "l10n", withExtension: "json")
        if url == nil, let p = ProcessInfo.processInfo.environment["L10N_JSON"] { url = URL(fileURLWithPath: p) }
        guard let url, let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = obj["strings"] as? [String: [String: String]] else { return [:] }
        return strings
    }

    static func t(_ en: String, _ lang: Lang) -> String {
        if lang == .en { return en }
        if let s = table[en]?[lang.rawValue], !s.isEmpty { return s }
        return en
    }
}

/// 화면 글: 영어 문장을 열쇠로 쓰고 베트남어는 코드에 바로 둔다
func tx(_ en: String, _ vi: String, _ lang: Lang, _ args: [String: String] = [:]) -> String {
    var s = lang == .vi ? vi : L.t(en, lang)
    for (k, v) in args { s = s.replacingOccurrences(of: "{\(k)}", with: v) }
    return s
}
