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
                // 자주 보내는 할 일
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(state.site.templates, id: \.title) { t in
                            Button {
                                withAnimation(.smooth) { state.composeText = t.text; state.makeCard(); state.sentAt = nil }
                            } label: {
                                Label(t.title, systemImage: t.symbol)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(state.composeText == t.text ? Color.white : Color.primary)
                                    .padding(.horizontal, 14).padding(.vertical, 9)
                            }
                            .buttonStyle(.plain)
                            .glassEffect(state.composeText == t.text ? .regular.tint(Theme.accent).interactive() : .regular.interactive(), in: .capsule)
                        }
                    }
                    .padding(2)
                }

                // 입력
                VStack(alignment: .leading, spacing: 12) {
                    TextEditor(text: $state.composeText)
                        .font(.body)
                        .frame(minHeight: 92)
                        .scrollContentBackground(.hidden)
                    HStack(spacing: 12) {
                        Button {
                            speech.toggle { text in state.composeText = text }
                        } label: {
                            Image(systemName: speech.isRecording ? "waveform" : "mic.fill")
                                .font(.title2)
                                .foregroundStyle(speech.isRecording ? Theme.red : Theme.accent)
                                .frame(width: 56, height: 56)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)

                        Button {
                            withAnimation(.smooth) { state.makeCard(); state.sentAt = nil }
                        } label: {
                            Label("카드 만들기", systemImage: "wand.and.sparkles")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                        .demo("compose.make") { withAnimation(.smooth) { state.makeCard(); state.sentAt = nil } }
                    }
                    Divider().opacity(0.35)
                    RecipientsLine(workers: state.site.workers)
                }
                .glassCard()

                if let card = state.card {
                    HStack {
                        Text("근로자 화면 미리보기").font(.headline)
                        Spacer()
                        if langs.count > 1 {
                            Picker("언어", selection: $previewLang) {
                                ForEach(langs) { Text($0.native).tag($0) }
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 190)
                            .demo("compose.lang") { withAnimation(.smooth) { previewLang = .en } }
                        }
                    }
                    .padding(.horizontal, 4)
                    CardPreview(card: card, lang: previewLang, showKorean: true)
                    SendBar(card: card)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .demoScroll("compose")
        .screen()
        .navigationTitle("할 일 보내기")

    }
}

/// 근로자가 받는 카드 모양
struct CardPreview: View {
    let card: WorkCard
    let lang: Lang
    var showKorean: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !card.steps.isEmpty {
                GlassList {
                    ForEach(Array(card.steps.enumerated()), id: \.element.id) { i, step in
                        StepRowCompact(step: step, lang: lang, showKorean: showKorean)
                        if i < card.steps.count - 1 { Divider().opacity(0.35).padding(.leading, 62) }
                    }
                }
            }
            if !card.cautions.isEmpty {
                CautionChips(cautions: card.cautions, lang: lang)
            }
            if !card.unknown.isEmpty {
                HStack(alignment: .top, spacing: 12) {
                    Pictogram(symbol: "exclamationmark.bubble.fill", color: Theme.red, size: 42)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("용어집에 없는 말이 있어요").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.red)
                        ForEach(card.unknown, id: \.self) { Text("“\($0)”").font(.subheadline) }
                        Text("잘못 번역될 수 있어 보내지 않았어요").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .glassCard(radius: 24, tint: Theme.red, padding: 14)
            }
        }
    }
}

struct StepRowCompact: View {
    let step: CardStep
    let lang: Lang
    var showKorean: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Pictogram(symbol: step.symbol, size: 48)
            VStack(alignment: .leading, spacing: 3) {
                if let w = step.when.phrase {
                    Text(lang == .vi ? w.vi : w.en)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(step.line(lang))
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                if showKorean {
                    Text(step.koLine).font(.caption).foregroundStyle(.tertiary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
    }
}

struct RecipientsLine: View {
    let workers: [Worker]
    var body: some View {
        let vi = workers.filter { $0.lang == .vi }.count
        let en = workers.count - vi
        HStack(spacing: 10) {
            HStack(spacing: -10) {
                ForEach(workers) { w in
                    Text(String(w.nameLocal.prefix(1)))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 30, height: 30)
                        .background(Color(red: 0.92, green: 0.96, blue: 0.94), in: .circle)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                }
            }
            Text("\(workers.count)명에게")
                .font(.subheadline.weight(.semibold))
            Spacer()
            Text([vi > 0 ? "베트남어 \(vi)" : nil, en > 0 ? "영어 \(en)" : nil].compactMap { $0 }.joined(separator: " · "))
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }
}

struct StepTile: View {
    let step: CardStep
    let lang: Lang
    var showKorean: Bool
    var big = false

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Pictogram(symbol: step.symbol, size: big ? 64 : 54)
            VStack(alignment: .leading, spacing: 4) {
                if let w = step.when.phrase {
                    Text(lang == .vi ? w.vi : w.en)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(step.line(lang))
                    .font(big ? .title3.weight(.bold) : .headline)
                    .fixedSize(horizontal: false, vertical: true)
                if showKorean {
                    Text(step.koLine).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .glassCard(radius: 26, padding: 14)
    }
}

struct SendBar: View {
    @Environment(AppState.self) private var state
    let card: WorkCard

    var body: some View {
        VStack(spacing: 10) {
            if let t = state.sentAt {
                let ok = state.site.workers.filter { $0.ack == .understood }.count
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Theme.accent)
                    Text("\(t) 보냄").font(.headline)
                    Spacer()
                    Text("확인 \(ok)/\(state.site.workers.count)").font(.headline).monospacedDigit().foregroundStyle(Theme.accent)
                }
                .glassCard(radius: 22, tint: Theme.accent, padding: 14)
            }
            Button {
                withAnimation(.smooth) { state.sentAt = "09:12" }
            } label: {
                Label("\(state.site.workers.count)명에게 보내기", systemImage: "paperplane.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .disabled(!card.isSendable)
            .sensoryFeedback(.success, trigger: state.sentAt)
            .demo("compose.send") { withAnimation(.smooth) { state.sentAt = "09:12" } }
        }
    }
}
