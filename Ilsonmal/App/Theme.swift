import SwiftUI

enum Theme {
    static let accent = Color(red: 0.10, green: 0.45, blue: 0.32)
    static let red = Color(red: 0.86, green: 0.26, blue: 0.24)
    static let orange = Color(red: 0.93, green: 0.52, blue: 0.10)
    static let blue = Color(red: 0.20, green: 0.45, blue: 0.86)
    static let gray = Color(red: 0.55, green: 0.58, blue: 0.62)

    static func color(_ level: AttentionLevel) -> Color {
        switch level {
        case .red: return red
        case .orange: return orange
        case .blue: return blue
        }
    }

    /// 픽토그램 색 (작업 종류별, 채도 낮춤)
    static func tint(for symbol: String) -> Color {
        switch symbol {
        case "fork.knife", "carrot.fill", "flame.fill", "list.clipboard.fill":
            return Color(red: 0.93, green: 0.50, blue: 0.22)
        case "drop.circle.fill", "bubbles.and.sparkles.fill", "drop.fill", "hands.sparkles.fill":
            return Color(red: 0.16, green: 0.60, blue: 0.70)
        case "basket.fill", "leaf.fill", "camera.macro", "line.3.horizontal.decrease.circle.fill":
            return Color(red: 0.27, green: 0.62, blue: 0.33)
        case "wrench.and.screwdriver.fill", "magnifyingglass", "shippingbox.fill", "square.stack.3d.up.fill":
            return Color(red: 0.34, green: 0.42, blue: 0.80)
        case "creditcard.fill", "cart.fill":
            return Color(red: 0.80, green: 0.58, blue: 0.16)
        default:
            return accent
        }
    }
}

/// 유리 효과가 보이도록 옅은 색 면을 깐다.
struct AppBackground: View {
    var body: some View {
        MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.62, 0.42], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ],
            colors: [
                Color(red: 0.76, green: 0.91, blue: 0.84), Color(red: 0.90, green: 0.95, blue: 0.95), Color(red: 0.80, green: 0.87, blue: 0.98),
                Color(red: 0.91, green: 0.96, blue: 0.94), Color(red: 0.97, green: 0.98, blue: 0.98), Color(red: 0.86, green: 0.90, blue: 0.99),
                Color(red: 0.97, green: 0.95, blue: 0.90), Color(red: 0.90, green: 0.94, blue: 0.96), Color(red: 0.90, green: 0.92, blue: 0.99)
            ]
        )
        .ignoresSafeArea()
    }
}

extension View {
    func glassCard(radius: CGFloat = 28, tint: Color? = nil, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(tint.map { Glass.regular.tint($0.opacity(0.14)) } ?? Glass.regular,
                         in: .rect(cornerRadius: radius, style: .continuous))
    }

    func screen() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(AppBackground())
    }
}

// MARK: - 공통 부품

/// 작업·주의사항 아이콘 (연한 색 바탕 + 진한 기호)
struct Pictogram: View {
    let symbol: String
    var color: Color? = nil
    var size: CGFloat = 52
    var filled = false

    var body: some View {
        let c = color ?? Theme.tint(for: symbol)
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(filled ? Color.white : c)
            .frame(width: size, height: size)
            .background(filled ? c : c.opacity(0.14), in: .rect(cornerRadius: size * 0.32, style: .continuous))
    }
}

/// 여러 줄을 한 유리 묶음 안에 넣는 목록 (iOS 설정 앱처럼)
struct GlassList<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(spacing: 0) { content }
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 26, style: .continuous))
    }
}

struct Chip: View {
    let text: String
    var color: Color = .secondary
    var symbol: String? = nil
    var body: some View {
        HStack(spacing: 4) {
            if let symbol { Image(systemName: symbol).font(.caption2.weight(.bold)) }
            Text(text).font(.caption.weight(.semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.12), in: Capsule())
        .lineLimit(1)
    }
}

struct VisaChip: View {
    let visa: Visa
    var body: some View { Chip(text: "\(visa.code) \(visa.ko)") }
}

enum AvatarState { case ok, confused, absent, problem }

struct Avatar: View {
    let worker: Worker
    var size: CGFloat = 44
    var state: AvatarState? = nil

    private var ring: Color {
        switch state {
        case .ok: return Theme.accent
        case .confused: return Theme.blue
        case .problem: return Theme.red
        case .absent, .none: return Theme.gray.opacity(0.6)
        }
    }

    private var badgeSymbol: String? {
        switch state {
        case .ok: return "checkmark"
        case .confused: return "questionmark"
        case .problem: return "exclamationmark"
        default: return nil
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Text(String(worker.nameLocal.prefix(1)))
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: size, height: size)
                .glassEffect(.regular.tint(Theme.accent.opacity(0.10)), in: .circle)
                .overlay {
                    if state != nil {
                        Circle()
                            .strokeBorder(ring, style: StrokeStyle(lineWidth: 3, dash: state == .absent ? [4, 4] : []))
                            .padding(-5)
                    }
                }
            if let badge = badgeSymbol {
                Image(systemName: badge)
                    .font(.system(size: size * 0.22, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: size * 0.4, height: size * 0.4)
                    .background(ring, in: .circle)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
                    .offset(x: 5, y: 5)
            }
        }
    }
}

/// 원형 게이지
struct RingGauge: View {
    let value: Double
    let limit: Double
    var color: Color
    var lineWidth: CGFloat = 7

    var body: some View {
        ZStack {
            Circle().stroke(Color.primary.opacity(0.08), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(value / limit, 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

/// 요일별 막대 (막대 = 기록, 주황 = 양쪽 기록 다름, 점선 = 예정)
struct WeekBars: View {
    let owner: [Double]
    let mine: [Double]
    var plannedDay: Int? = nil
    var plannedHours: Double = 0
    var labels: [String] = Rules.days
    var height: CGFloat = 64

    var body: some View {
        let top = max((owner + mine).max() ?? 1, max(plannedHours, 6))
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7, id: \.self) { i in
                let o = owner[i], m = mine[i]
                let diff = o != m
                let planned = plannedDay == i && o == 0
                VStack(spacing: 5) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.05))
                        if planned {
                            RoundedRectangle(cornerRadius: 6)
                                .strokeBorder(Theme.orange, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                                .frame(height: height * plannedHours / top)
                        }
                        if max(o, m) > 0 {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(diff ? Theme.orange : Theme.accent.opacity(0.85))
                                .frame(height: height * max(o, m) / top)
                        }
                    }
                    .frame(height: height)
                    Text(labels[i])
                        .font(.caption2.weight(diff || planned ? .bold : .regular))
                        .foregroundStyle(diff || planned ? Theme.orange : .secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

struct SectionTitle: View {
    let text: String
    var count: Int? = nil
    var body: some View {
        HStack(spacing: 8) {
            Text(text).font(.title3.weight(.bold))
            if let count {
                Text("\(count)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Theme.orange, in: Capsule())
            }
            Spacer()
        }
        .padding(.horizontal, 4)
        .padding(.top, 4)
    }
}

/// 가로 흐름 배치
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, width: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxW, x > 0 { x = 0; y += rowH + spacing; rowH = 0 }
            x += s.width + spacing
            rowH = max(rowH, s.height)
            width = max(width, x)
        }
        return CGSize(width: min(width, maxW), height: y + rowH)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX, x > bounds.minX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}

/// 주의사항 칩 (아이콘 + 짧은 말)
struct CautionChips: View {
    let cautions: [Phrase]
    let lang: Lang?   // nil 이면 한국어

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(cautions, id: \.self) { c in
                HStack(spacing: 6) {
                    Image(systemName: c.symbol)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.orange)
                    Text(lang.map { c.text($0) } ?? c.ko)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Theme.orange.opacity(0.10), in: Capsule())
            }
        }
    }
}

/// 아이콘 + 한 줄 버튼 타일
struct IconTile: View {
    let symbol: String
    let title: String
    var subtitle: String? = nil
    var color: Color = Theme.accent

    var body: some View {
        HStack(spacing: 14) {
            Pictogram(symbol: symbol, color: color, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundStyle(.primary)
                if let subtitle { Text(subtitle).font(.subheadline).foregroundStyle(.secondary) }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.tertiary)
        }
        .glassCard(radius: 24, padding: 14)
    }
}
