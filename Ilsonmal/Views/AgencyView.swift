import SwiftUI

struct AgencyView: View {
    private let grievances = DemoData.grievances

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("광주 북구 외국인 일터").font(.largeTitle.bold())
                    Text("12월 11일 기준 · 시연용 가상 데이터").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)

                GlassEffectContainer(spacing: 10) {
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            StatTile(value: "42", label: "등록 일터 (가게 18 · 농가 9 · 공장 15)")
                            StatTile(value: "167", label: "일하는 사람")
                        }
                        HStack(spacing: 10) {
                            StatTile(value: "3", label: "허가 확인 필요", color: Theme.red)
                            StatTile(value: "5", label: "근무 기록 차이", color: Theme.orange)
                            StatTile(value: "7", label: "오늘 통역 연결", color: Theme.accent)
                        }
                    }
                }

                SectionTitle(text: "고충 접수", trailing: "원문은 근로자 언어")
                VStack(spacing: 10) {
                    ForEach(grievances) { g in GrievanceRow(item: g) }
                }

                Button {
                } label: {
                    Label("점검 전 자가진단 보고서 만들기", systemImage: "doc.badge.gearshape")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)

                Text("근로시간 미준수, 숙식비, 임금 지급 같은 실태점검 항목을 일터별로 미리 확인해요.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .toolbar { ToolbarItem(placement: .topBarTrailing) { RoleSwitchButton() } }
    }
}

struct GrievanceRow: View {
    let item: Grievance
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(item.who).font(.subheadline.weight(.semibold))
                Text(item.site).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(item.time).font(.caption).foregroundStyle(.secondary)
            }
            Text(item.summary).font(.body.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
            Text("원문: " + item.original).font(.footnote).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                Chip(text: item.category, color: item.urgent ? Theme.red : Theme.accent)
                if item.urgent { Chip(text: "먼저 처리", color: Theme.red) }
                Spacer()
                Button("\(item.lang.ko)로 답하기") {}
                    .buttonStyle(.glass)
                    .controlSize(.small)
                    .font(.footnote.weight(.semibold))
            }
        }
        .glassCard(radius: 22, padding: 14)
    }
}
