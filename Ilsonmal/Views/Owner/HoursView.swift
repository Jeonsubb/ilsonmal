import SwiftUI

struct HoursView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Legend(color: Theme.accent, text: "기록 일치")
                    Legend(color: Theme.orange, text: "기록 다름")
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 2)
                            .strokeBorder(Theme.orange, style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                            .frame(width: 10, height: 10)
                        Text("예정").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 4)
                ForEach(state.site.workers) { w in WorkerHoursCard(worker: w) }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle("이번 주 근무")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text("12.7 – 13").font(.subheadline.weight(.semibold)).padding(.horizontal, 6)
            }
        }
    }
}

struct WorkerHoursCard: View {
    @Environment(AppState.self) private var state
    let worker: Worker

    var body: some View {
        let mismatch = Rules.mismatchDays(worker)
        let status = Rules.limitStatus(worker)
        let total = Rules.total(worker.ownerHours)
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Avatar(worker: worker, size: 42)
                VStack(alignment: .leading, spacing: 3) {
                    Text(worker.name).font(.headline)
                    VisaChip(visa: worker.visa)
                }
                Spacer()
                if let s = status {
                    let c = s.willExceed ? Theme.orange : Theme.accent
                    HStack(spacing: 8) {
                        VStack(alignment: .trailing, spacing: 0) {
                            Text("\(Rules.hours(s.used))/\(Rules.hours(s.limit))h")
                                .font(.headline).monospacedDigit().foregroundStyle(c)
                            Text("허가 \(s.scope)").font(.caption2).foregroundStyle(.secondary)
                        }
                        RingGauge(value: s.used, limit: s.limit, color: c, lineWidth: 6)
                            .frame(width: 38, height: 38)
                    }
                } else {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(Rules.hours(total) + "h").font(.headline).monospacedDigit()
                        Text("이번 주").font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }

            WeekBars(owner: worker.ownerHours, mine: worker.selfHours,
                     plannedDay: worker.planned?.day, plannedHours: worker.planned?.hours ?? 0)

            HStack(spacing: 8) {
                if let s = status, s.willExceed {
                    Chip(text: "\(Rules.days[worker.planned?.day ?? 4]) +\(Rules.hours(s.planned))h → 초과", color: Theme.orange, symbol: "hourglass")
                }
                if !mismatch.isEmpty {
                    let diff = Rules.total(worker.selfHours) - total
                    Chip(text: "\(mismatch.map { Rules.days[$0] }.joined(separator: "·")) 본인 +\(Rules.hours(diff))h",
                         color: Theme.orange, symbol: "clock.badge.exclamationmark")
                }
                Spacer(minLength: 0)
                Button { state.route = .payslip(worker, nil) } label: {
                    Image(systemName: "doc.text.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.accent)
                .glassEffect(.regular.interactive(), in: .circle)
                .demo("pay.\(worker.id)") { state.route = .payslip(worker, nil) }
            }
        }
        .glassCard()
    }
}
