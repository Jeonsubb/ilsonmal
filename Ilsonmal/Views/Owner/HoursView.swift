import SwiftUI

struct HoursView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("사장님 기록과 본인 기록을 나란히 봐요. 다르면 표시돼요.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
                ForEach(state.site.workers) { w in WorkerHoursCard(worker: w) }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .navigationTitle("이번 주 근무")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text("12.7 – 12.13").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

struct WorkerHoursCard: View {
    @Environment(AppState.self) private var state
    let worker: Worker

    var body: some View {
        let mismatch = Set(Rules.mismatchDays(worker))
        let status = Rules.limitStatus(worker)
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Avatar(worker: worker, size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(worker.name).font(.headline)
                    VisaChip(visa: worker.visa)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(Rules.hours(Rules.total(worker.ownerHours)) + "시간")
                        .font(.title3.weight(.bold)).monospacedDigit()
                    if !mismatch.isEmpty {
                        Text("본인 " + Rules.hours(Rules.total(worker.selfHours)) + "시간")
                            .font(.caption.weight(.semibold)).foregroundStyle(Theme.orange)
                    }
                }
            }

            if let s = status {
                let color = s.willExceed ? Theme.orange : Theme.accent
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("허가 시간 · \(s.scope) \(Rules.hours(s.used)) / \(Rules.hours(s.limit))시간")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(color)
                        Spacer()
                        if s.planned > 0 {
                            Text("예정 +\(Rules.hours(s.planned))").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    LimitBar(used: s.used, planned: s.planned, limit: s.limit, color: color)
                    if s.willExceed {
                        Text("예정대로 일하면 \(Rules.hours(s.projected - s.limit))시간 넘어요. 시간을 줄이거나 주말로 옮겨 주세요.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }

            DayGrid(owner: worker.ownerHours, mine: worker.selfHours, mismatch: mismatch,
                    plannedDay: worker.planned?.day)

            HStack(spacing: 10) {
                if !mismatch.isEmpty {
                    Button("기록 맞추기") {}
                        .buttonStyle(.glass)
                }
                Button("명세서 초안") { state.route = .payslip(worker, nil) }
                    .buttonStyle(.glass)
                Spacer()
            }
            .controlSize(.small)
            .font(.footnote.weight(.semibold))
        }
        .glassCard()
    }
}

struct DayGrid: View {
    let owner: [Double]
    let mine: [Double]
    let mismatch: Set<Int>
    var plannedDay: Int?
    var labels: [String] = Rules.days
    var ownerLabel = "사장님"
    var mineLabel = "본인"

    var body: some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 6) {
            GridRow {
                Text("").frame(width: 44)
                ForEach(0..<7, id: \.self) { i in
                    Text(labels[i]).font(.caption).foregroundStyle(i == plannedDay ? Theme.accent : .secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            row(ownerLabel, owner)
            row(mineLabel, mine)
        }
    }

    private func row(_ title: String, _ values: [Double]) -> some View {
        GridRow {
            Text(title).font(.caption).foregroundStyle(.secondary).frame(width: 44, alignment: .leading)
            ForEach(0..<7, id: \.self) { i in
                let v = values[i]
                let bad = mismatch.contains(i)
                Text(v == 0 ? "–" : Rules.hours(v))
                    .font(.subheadline.weight(bad ? .bold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(bad ? Theme.orange : (v == 0 ? .secondary : .primary))
                    .frame(maxWidth: .infinity, minHeight: 28)
                    .background(bad ? Theme.orange.opacity(0.12) : Color.primary.opacity(0.03),
                                in: .rect(cornerRadius: 8))
            }
        }
    }
}
