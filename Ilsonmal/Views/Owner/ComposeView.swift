import SwiftUI

struct ComposeView: View {
    @Environment(AppState.self) private var state
    @State private var previewLang: Lang = .vi
    @State private var speech = SpeechInput()

    private var langs: [Lang] {
        var seen: [Lang] = []
        for w in state.site.workers where !seen.contains(w.lang) { seen.append(w.lang) }
        return seen
    }

    var body: some View {
        @Bindable var state = state
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("말하거나 적어 주세요").font(.subheadline).foregroundStyle(.secondary)
                    TextEditor(text: $state.composeText)
                        .font(.body)
                        .frame(minHeight: 110)
                        .scrollContentBackground(.hidden)
                    HStack(spacing: 10) {
                        Button {
                            speech.toggle { text in state.composeText = text }
                        } label: {
                            Label(speech.isRecording ? "듣는 중…" : "말로 입력",
                                  systemImage: speech.isRecording ? "waveform" : "mic.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.large)

                        Button {
                            withAnimation(.smooth) { state.makeCard(); state.sentAt = nil }
                        } label: {
                            Label("카드 만들기", systemImage: "rectangle.stack")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                    }
                    if let err = speech.error {
                        Text(err).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .glassCard()

                RecipientsRow(workers: state.site.workers)

                if let card = state.card {
                    if langs.count > 1 {
                        Picker("미리보기 언어", selection: $previewLang) {
                            ForEach(langs) { Text($0.ko).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }
                    CardPreview(card: card, lang: previewLang)
                    SendBar(card: card)
                } else {
                    Text("카드를 만들면 근로자 언어로 어떻게 보이는지 여기 나와요.")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .glassCard()
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .navigationTitle("오늘 할 일 보내기")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("기본 예시") { state.composeText = state.site.sample; state.makeCard() }
                    Button("용어집에 없는 말 예시") { state.composeText = state.site.unknownSample; state.makeCard() }
                } label: { Image(systemName: "text.badge.plus") }
            }
        }
    }
}

struct RecipientsRow: View {
    let workers: [Worker]
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("받을 사람 \(workers.count)명").font(.subheadline).foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(workers) { w in
                        HStack(spacing: 6) {
                            Text(w.name).font(.subheadline.weight(.medium))
                            Text(w.lang.ko).font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .glassEffect(.regular, in: .capsule)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 2)
            }
        }
    }
}

struct CardPreview: View {
    let card: WorkCard
    let lang: Lang

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("근로자에게 이렇게 보여요").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Chip(text: lang.native, color: Theme.accent)
            }
            if card.steps.isEmpty && card.unknown.isEmpty {
                Text("할 일을 찾지 못했어요. 작업·장소를 넣어 다시 말해 주세요.")
                    .font(.subheadline)
            }
            ForEach(Array(card.steps.enumerated()), id: \.element.id) { i, step in
                StepRow(index: i + 1, step: step, lang: lang, showKorean: true)
                if i < card.steps.count - 1 { Divider().opacity(0.5) }
            }
            if !card.cautions.isEmpty {
                CautionBox(cautions: card.cautions, lang: lang, showKorean: true)
            }
            if !card.unknown.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label("용어집에 없는 말이 있어요", systemImage: "exclamationmark.bubble")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.red)
                    ForEach(card.unknown, id: \.self) { u in
                        Text("“\(u)”").font(.subheadline)
                    }
                    Text("잘못 번역될 수 있어 보내지 않았어요. 무엇을, 어디서, 언제까지 할지 다르게 말해 주세요.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .glassCard(radius: 18, tint: Theme.red, padding: 12)
            }
        }
        .glassCard()
    }
}

struct StepRow: View {
    let index: Int
    let step: CardStep
    let lang: Lang
    var showKorean: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(index)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Theme.accent, in: .circle)
            VStack(alignment: .leading, spacing: 3) {
                if let w = step.when.phrase {
                    Text(lang == .vi ? w.vi : w.en).font(.caption.weight(.semibold)).foregroundStyle(Theme.accent)
                }
                Text(step.line(lang)).font(.title3.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if showKorean {
                    Text(step.koLine).font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct CautionBox: View {
    let cautions: [Phrase]
    let lang: Lang
    var showKorean: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(lang == .vi ? "Chú ý" : "Be careful", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.orange)
            ForEach(cautions, id: \.self) { c in
                VStack(alignment: .leading, spacing: 1) {
                    Text("· " + c.text(lang)).font(.body)
                    if showKorean { Text("  " + c.ko).font(.caption).foregroundStyle(.secondary) }
                }
            }
        }
        .glassCard(radius: 18, tint: Theme.orange, padding: 12)
    }
}

struct SendBar: View {
    @Environment(AppState.self) private var state
    let card: WorkCard

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let t = state.sentAt {
                let ok = state.site.workers.filter { $0.ack == .understood }.count
                Label("\(t) 보냄 · \(state.site.workers.count)명 중 \(ok)명 확인", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .glassCard(radius: 18, tint: Theme.accent, padding: 12)
            }
            Button {
                withAnimation(.smooth) { state.sentAt = "09:12" }
            } label: {
                Label("\(state.site.workers.count)명에게 보내기", systemImage: "paperplane.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .disabled(!card.isSendable)
            Text("농작업·주방·공장 용어집으로 바꾼 뒤 번역해요. 용어집에 없는 말은 먼저 되물어요.")
                .font(.footnote).foregroundStyle(.secondary)
                .padding(.horizontal, 4)
        }
    }
}
