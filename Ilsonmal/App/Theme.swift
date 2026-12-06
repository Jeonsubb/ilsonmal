import SwiftUI

enum Theme {
    static let accent = Color(red: 0.10, green: 0.42, blue: 0.30)
    static let red = Color(red: 0.80, green: 0.22, blue: 0.20)
    static let orange = Color(red: 0.86, green: 0.47, blue: 0.06)
    static let blue = Color(red: 0.18, green: 0.40, blue: 0.78)

    static func color(_ level: AttentionLevel) -> Color {
        switch level {
        case .red: return red
        case .orange: return orange
        case .blue: return blue
        }
    }
}

/// 유리 효과가 보이도록 아주 옅은 색 그라데이션을 깐다.
struct AppBackground: View {
    var body: some View {
        MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.6, 0.45], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ],
            colors: [
                Color(red: 0.82, green: 0.93, blue: 0.87), Color(red: 0.95, green: 0.97, blue: 0.97), Color(red: 0.86, green: 0.91, blue: 0.98),
                Color(red: 0.93, green: 0.97, blue: 0.95), Color(red: 0.98, green: 0.98, blue: 0.98), Color(red: 0.90, green: 0.93, blue: 0.99),
                Color(red: 0.95, green: 0.97, blue: 0.96), Color(red: 0.88, green: 0.94, blue: 0.96), Color(red: 0.94, green: 0.95, blue: 0.99)
            ]
        )
        .ignoresSafeArea()
    }
}

extension View {
    /// 유리 카드
    func glassCard(radius: CGFloat = 24, tint: Color? = nil, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(tint.map { Glass.regular.tint($0.opacity(0.16)) } ?? Glass.regular,
                         in: .rect(cornerRadius: radius))
    }

    func screen() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(AppBackground())
    }
}

struct Chip: View {
    let text: String
    var color: Color = .secondary
    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12), in: Capsule())
            .lineLimit(1)
    }
}

struct VisaChip: View {
    let visa: Visa
    var body: some View { Chip(text: "\(visa.code) \(visa.ko)", color: .secondary) }
}

struct Avatar: View {
    let worker: Worker
    var size: CGFloat = 40
    var body: some View {
        Text(String(worker.nameLocal.prefix(1)))
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: size, height: size)
            .glassEffect(.regular.tint(Theme.accent.opacity(0.12)), in: .circle)
    }
}

struct SectionTitle: View {
    let text: String
    var trailing: String? = nil
    var body: some View {
        HStack {
            Text(text).font(.headline)
            Spacer()
            if let trailing { Text(trailing).font(.subheadline).foregroundStyle(.secondary) }
        }
        .padding(.horizontal, 4)
        .padding(.top, 6)
    }
}

/// 가로 막대 (시간 한도)
struct LimitBar: View {
    let used: Double
    let planned: Double
    let limit: Double
    var color: Color

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let scale = max(limit, used + planned)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.07))
                Capsule().fill(color.opacity(0.35))
                    .frame(width: w * min((used + planned) / scale, 1))
                Capsule().fill(color)
                    .frame(width: w * min(used / scale, 1))
                Rectangle().fill(Color.primary.opacity(0.55))
                    .frame(width: 2)
                    .offset(x: w * limit / scale - 1)
            }
        }
        .frame(height: 10)
    }
}
