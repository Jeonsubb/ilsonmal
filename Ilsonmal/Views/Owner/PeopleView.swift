import SwiftUI

struct PeopleView: View {
    @Environment(AppState.self) private var state
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(state.site.workers) { w in
                    Button { state.route = .permit(w) } label: { PersonCard(worker: w) }
                        .buttonStyle(.plain)
                }
                Button { state.route = .invite } label: {
                    VStack(spacing: 10) {
                        Image(systemName: "plus")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 56, height: 56)
                            .glassEffect(.regular.tint(Theme.accent.opacity(0.12)), in: .circle)
                        Text("근로자 초대").font(.subheadline.weight(.semibold))
                        Text("코드 · QR로 합류").font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 186)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle("함께 일하는 사람")
    }
}

struct PermitBadge: View {
    let worker: Worker
    var body: some View {
        switch worker.permit {
        case .notNeeded:
            Chip(text: "허가 불필요", color: Theme.gray, symbol: "checkmark.seal")
        case .ok:
            Chip(text: "허가 확인", color: Theme.accent, symbol: "checkmark.seal.fill")
        case .wrongPlace:
            Chip(text: "근무처 다름", color: Theme.red, symbol: "xmark.seal.fill")
        case .expiring:
            Chip(text: "만료 임박", color: Theme.orange, symbol: "exclamationmark.triangle.fill")
        }
    }
}

struct PersonCard: View {
    let worker: Worker
    var body: some View {
        VStack(spacing: 8) {
            Avatar(worker: worker, size: 58, state: worker.permit.isProblem ? .problem : nil)
                .padding(.top, 4)
            Text(worker.name).font(.headline).lineLimit(1)
            Text("\(worker.country) · \(worker.lang.native)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
            VisaChip(visa: worker.visa)
            PermitBadge(worker: worker)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 186)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
    }
}
