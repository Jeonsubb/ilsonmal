import SwiftUI
import Charts

struct AgencyView: View {
    private let grievances = DemoData.grievances
    private let sites: [(String, Int, Color)] = [
        ("가게", 18, Color(red: 0.93, green: 0.50, blue: 0.22)),
        ("공장", 15, Color(red: 0.34, green: 0.42, blue: 0.80)),
        ("농가", 9, Color(red: 0.27, green: 0.62, blue: 0.33))
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("12월 11일 · 시연 데이터").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    Text("광주 북구").font(.system(size: 34, weight: .heavy))
                }
                .padding(.horizontal, 4)

                HStack(spacing: 16) {
                    Chart(sites, id: \.0) { s in
                        SectorMark(angle: .value("일터", s.1), innerRadius: .ratio(0.64), angularInset: 2)
                            .foregroundStyle(s.2)
                            .cornerRadius(4)
                    }
                    .chartLegend(.hidden)
                    .frame(width: 120, height: 120)
                    .overlay {
                        VStack(spacing: 0) {
                            Text("42").font(.title.weight(.heavy))
                            Text("일터").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(sites, id: \.0) { s in
                            HStack(spacing: 8) {
                                Circle().fill(s.2).frame(width: 10, height: 10)
                                Text(s.0).font(.subheadline.weight(.semibold))
                                Spacer()
                                Text("\(s.1)").font(.subheadline.weight(.bold)).monospacedDigit()
                            }
                        }
                        Divider().opacity(0.4)
                        HStack {
                            Image(systemName: "person.2.fill").foregroundStyle(Theme.accent)
                            Text("일하는 사람").font(.subheadline)
                            Spacer()
                            Text("167").font(.subheadline.weight(.bold))
                        }
                    }
                }
                .glassCard()

                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        StatTile(symbol: "xmark.seal.fill", value: "3", label: "허가 확인", color: Theme.red)
                        StatTile(symbol: "clock.badge.exclamationmark.fill", value: "5", label: "기록 차이", color: Theme.orange)
                        StatTile(symbol: "phone.connection.fill", value: "7", label: "오늘 통역", color: Theme.blue)
                    }
                }

                SectionTitle(text: "고충 접수", count: grievances.count)
                VStack(spacing: 10) {
                    ForEach(grievances) { g in GrievanceRow(item: g) }
                }

                Button {} label: {
                    Label("점검 전 자가진단 보고서", systemImage: "doc.badge.gearshape.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .toolbar { ToolbarItem(placement: .topBarTrailing) { RoleSwitchButton() } }
    }
}

struct GrievanceRow: View {
    let item: Grievance
    @State private var showOriginal = false

    private var symbol: String {
        switch item.category {
        case "안전": return "exclamationmark.triangle.fill"
        case "숙소": return "house.fill"
        case "임금", "임금 문의": return "creditcard.fill"
        default: return "bubble.left.fill"
        }
    }

    var body: some View {
        let color = item.urgent ? Theme.red : Theme.accent
        HStack(alignment: .top, spacing: 12) {
            Pictogram(symbol: symbol, color: color, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.who).font(.subheadline.weight(.bold))
                    Text(item.lang.native).font(.caption2.weight(.bold)).foregroundStyle(Theme.blue)
                    Spacer()
                    Text(item.time).font(.caption).foregroundStyle(.secondary)
                }
                Text(item.summary).font(.subheadline.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                if showOriginal {
                    Text(item.original).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 6) {
                    Chip(text: item.category, color: color)
                    if item.urgent { Chip(text: "먼저", color: Theme.red, symbol: "flame.fill") }
                    Spacer()
                    Button(showOriginal ? "원문 접기" : "원문") { withAnimation(.smooth) { showOriginal.toggle() } }
                        .font(.caption.weight(.bold))
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.blue)
                }
            }
        }
        .glassCard(radius: 24, padding: 14)
    }
}
