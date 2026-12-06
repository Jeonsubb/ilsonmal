import SwiftUI

struct PeopleView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(state.site.workers) { w in
                    Button { state.route = .permit(w) } label: { PersonRow(worker: w) }
                        .buttonStyle(.plain)
                }
                Text("체류자격에 따라 일할 수 있는 시간과 장소가 달라요. 고용 전에 확인하면 사장님과 근로자 모두 위반을 피할 수 있어요.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .navigationTitle("함께 일하는 사람")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { } label: { Image(systemName: "person.badge.plus") }
            }
        }
    }
}

struct PermitLine: View {
    let worker: Worker
    var body: some View {
        switch worker.permit {
        case .notNeeded:
            Label("별도 허가 없이 근무 가능", systemImage: "checkmark.seal")
                .foregroundStyle(.secondary)
        case .ok(let until):
            Label("시간제취업 허가 확인 · \(until)까지", systemImage: "checkmark.seal.fill")
                .foregroundStyle(Theme.accent)
        case .wrongPlace:
            Label("허가 근무처가 다른 곳이에요", systemImage: "xmark.seal.fill")
                .foregroundStyle(Theme.red)
        case .expiring(let d):
            Label("허가 만료 임박 · \(d)", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(Theme.orange)
        }
    }
}

struct PersonRow: View {
    let worker: Worker
    var body: some View {
        HStack(spacing: 12) {
            Avatar(worker: worker, size: 46)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(worker.name).font(.headline)
                    Text(worker.nameLocal).font(.footnote).foregroundStyle(.secondary)
                }
                HStack(spacing: 6) {
                    VisaChip(visa: worker.visa)
                    Text("\(worker.country) · \(worker.lang.ko)").font(.caption).foregroundStyle(.secondary)
                }
                PermitLine(worker: worker).font(.footnote.weight(.medium))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
        }
        .glassCard(radius: 22, padding: 14)
    }
}
