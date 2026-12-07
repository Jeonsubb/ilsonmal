import SwiftUI

// MARK: - 사장님: 대화 목록

struct OwnerChatList: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button { state.faceToFace = true } label: {
                    HStack(spacing: 14) {
                        Pictogram(symbol: "person.2.wave.2.fill", color: Theme.accent, size: 52, filled: true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("마주 보고 말하기").font(.headline).foregroundStyle(.primary)
                            Text("휴대폰을 사이에 두고 각자 자기 말로").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.tertiary)
                    }
                    .glassCard(radius: 26, padding: 14)
                }
                .buttonStyle(.plain)
                .demo("chat.face") { state.faceToFace = true }

                LevelsCard()

                SectionTitle(text: "대화")
                GlassList {
                    ForEach(Array(state.site.workers.enumerated()), id: \.element.id) { i, w in
                        Button { state.chatWith = w.id } label: { ChatRow(worker: w) }
                            .buttonStyle(.plain)
                            .demo("chat.row.\(w.id)") { state.chatWith = w.id }
                        if i < state.site.workers.count - 1 { Divider().opacity(0.35).padding(.leading, 58) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .screen()
        .navigationTitle("대화")
        .navigationDestination(item: $state.chatWith) { id in
            if let w = state.site.workers.first(where: { $0.id == id }) { OwnerThread(worker: w) }
        }
    }
}

/// 언제 무엇으로 소통하는지 (번역 대화 → 마주 보고 → 사람 통역사)
struct LevelsCard: View {
    var body: some View {
        HStack(spacing: 0) {
            level("1", "bubble.left.and.text.bubble.right.fill", "번역 대화", "평소 일")
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            level("2", "person.2.wave.2.fill", "마주 보고", "현장에서")
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            level("3", "phone.connection.fill", "통역사", "임금·다침·계약")
        }
        .glassCard(radius: 24, padding: 12)
    }
    private func level(_ n: String, _ symbol: String, _ title: String, _ sub: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.title3).foregroundStyle(Theme.accent).frame(height: 26)
            Text(title).font(.caption.weight(.bold))
            Text(sub).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ChatRow: View {
    @Environment(AppState.self) private var state
    let worker: Worker
    var body: some View {
        let last = state.chats[worker.id]?.last
        HStack(spacing: 12) {
            Avatar(worker: worker, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(worker.name).font(.subheadline.weight(.bold))
                    Text(worker.lang.native).font(.caption2.weight(.bold)).foregroundStyle(Theme.blue)
                }
                Text(last.map { $0.kind == .text ? $0.ko : "할 일 카드" } ?? "")
                    .font(.subheadline).foregroundStyle(last?.urgent == true ? Theme.red : .secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 4) {
                Text(last?.time ?? "").font(.caption).foregroundStyle(.secondary)
                if last?.fromOwner == false {
                    Circle().fill(last?.urgent == true ? Theme.red : Theme.accent).frame(width: 9, height: 9)
                }
            }
        }
        .padding(.vertical, 11)
        .contentShape(.rect)
    }
}

// MARK: - 사장님: 한 사람과의 대화

struct OwnerThread: View {
    @Environment(AppState.self) private var state
    let worker: Worker
    @State private var draft = ""
    @State private var notice: String? = nil

    private var messages: [ChatMessage] { state.chats[worker.id] ?? [] }
    /// 방금 다쳤다는 말이 왔으면 그에 맞는 말을 앞에 둔다
    private var phrases: [QuickPhrase] {
        let all = Talk.ownerPhrases
        guard messages.last(where: { !$0.fromOwner })?.urgent == true else { return all }
        let hurt = all.filter { $0.symbol == "bandage.fill" || $0.symbol == "car.fill" }
        return hurt + all.filter { !hurt.contains($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        Text("자기 말로 쓰면 상대 말로 바뀌어 전해져요")
                            .font(.caption).foregroundStyle(.secondary).padding(.top, 6)
                        ForEach(messages) { m in
                            Bubble(m: m, lang: worker.lang, ownerSide: true, worker: worker)
                                .id(m.id)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .onChange(of: messages.count) { _, _ in
                    withAnimation(.smooth) { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
                }
                .onAppear { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
            }
            composer
        }
        .screen()
        .navigationTitle(worker.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { state.faceToFace = true } label: { Image(systemName: "person.2.wave.2.fill") }
                    .demo("thread.face") { state.faceToFace = true }
                Button { state.route = .interpreter(worker) } label: { Image(systemName: "phone.connection.fill") }
                    .demo("thread.interp") { state.route = .interpreter(worker) }
            }
        }
    }

    private var composer: some View {
        VStack(spacing: 8) {
            if let notice {
                Label(notice, systemImage: "exclamationmark.bubble.fill")
                    .font(.caption.weight(.semibold)).foregroundStyle(Theme.orange)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 6)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(phrases.enumerated()), id: \.offset) { i, p in
                        Button { sendPhrase(p) } label: {
                            Label(p.ko, systemImage: p.symbol).font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .capsule)
                        .demo("thread.quick.\(i)") { sendPhrase(p) }
                    }
                }
                .padding(.horizontal, 2).padding(.vertical, 2)
            }
            HStack(spacing: 8) {
                TextField("한국어로 쓰기", text: $draft)
                    .padding(.horizontal, 14).padding(.vertical, 11)
                    .glassEffect(.regular, in: .capsule)
                Button { sendDraft() } label: {
                    Image(systemName: "arrow.up").font(.headline.weight(.bold)).foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.tint(Theme.accent).interactive(), in: .circle)
                .disabled(draft.isEmpty)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    private func sendPhrase(_ p: QuickPhrase) {
        withAnimation(.smooth) {
            state.send(to: worker.id, ko: p.ko, vi: p.vi, en: p.en, fromOwner: true)
            notice = nil
        }
    }

    private func sendDraft() {
        guard let tr = Talk.translateOwner(draft, workplace: state.workplace) else {
            withAnimation { notice = "번역이 정확하지 않을 수 있어 보내지 않았어요. 쉬운 말로 바꾸거나 통역사를 불러 주세요." }
            return
        }
        withAnimation(.smooth) {
            state.send(to: worker.id, ko: draft, texts: tr, fromOwner: true)
            draft = ""; notice = nil
        }
    }
}

// MARK: - 말풍선

struct Bubble: View {
    @Environment(AppState.self) private var state
    let m: ChatMessage
    let lang: Lang
    /// 사장님 화면이면 true (한국어가 크게), 근로자 화면이면 false (모국어가 크게)
    let ownerSide: Bool
    var worker: Worker? = nil

    private var mine: Bool { m.fromOwner == ownerSide }

    var body: some View {
        switch m.kind {
        case .card(let title): cardRow(title)
        case .call: callRow
        case .text: textBubble
        }
    }

    private var textBubble: some View {
        let big = ownerSide ? m.ko : m.local(lang)
        let small = ownerSide ? m.local(lang) : m.ko
        return HStack {
            if mine { Spacer(minLength: 50) }
            VStack(alignment: mine ? .trailing : .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(big).font(.body.weight(.medium))
                        .foregroundStyle(mine ? Color.white : (m.urgent ? Theme.red : Color.primary))
                    HStack(alignment: .top, spacing: 5) {
                        Image(systemName: "globe").font(.caption2)
                        Text(small).font(.caption)
                    }
                    .foregroundStyle(mine ? Color.white.opacity(0.8) : Color.secondary)
                }
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(mine ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(m.urgent ? Theme.red.opacity(0.12) : Color.white.opacity(0.85)),
                            in: .rect(cornerRadius: 20, style: .continuous))
                if m.urgent && ownerSide && !m.fromOwner, let worker {
                    HStack(spacing: 8) {
                        Button { state.route = .interpreter(worker) } label: {
                            Label("통역사 연결", systemImage: "phone.connection.fill").font(.caption.weight(.bold))
                        }
                        .buttonStyle(.glass)
                        .demo("thread.urgent.interp") { state.route = .interpreter(worker) }
                        Button {} label: { Label("119", systemImage: "cross.case.fill").font(.caption.weight(.bold)) }
                            .buttonStyle(.glass).tint(Theme.red)
                    }
                }
                Text(m.time).font(.caption2).foregroundStyle(.tertiary)
            }
            if !mine { Spacer(minLength: 50) }
        }
    }

    private func cardRow(_ title: String) -> some View {
        HStack(spacing: 12) {
            Pictogram(symbol: "list.bullet.rectangle.portrait.fill", color: Theme.accent, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(ownerSide ? "할 일 카드 · \(title)" : tx("Today's tasks", "Việc hôm nay", lang)).font(.subheadline.weight(.bold))
                Text(ownerSide ? "보냄 \(m.time)" : m.time).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .glassCard(radius: 20, padding: 12)
    }

    private var callRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(ownerSide ? "통역 통화 요약" : tx("Interpreter call summary", "Tóm tắt cuộc gọi phiên dịch", lang),
                  systemImage: "phone.connection.fill")
                .font(.subheadline.weight(.bold)).foregroundStyle(Theme.blue)
            Text(ownerSide ? m.ko : m.local(lang)).font(.subheadline)
            Text(ownerSide ? m.local(lang) : m.ko).font(.caption).foregroundStyle(.secondary)
        }
        .glassCard(radius: 20, tint: Theme.blue, padding: 14)
    }
}

// MARK: - 근로자: 대화

struct WorkerChatView: View {
    @Environment(AppState.self) private var state
    private var lang: Lang { state.workerLang }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        HStack(spacing: 10) {
                            StoreLogo(workplace: state.mySite.workplace, name: state.mySite.name, size: 38)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(tx("Employer {name}", "Chủ {name}", lang, ["name": state.mySite.owner])).font(.subheadline.weight(.bold))
                                Text(state.mySite.name).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.top, 4)
                        ForEach(state.workerChat) { m in
                            Bubble(m: m, lang: lang, ownerSide: false).id(m.id)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .onChange(of: state.workerChat.count) { _, _ in
                    withAnimation(.smooth) { proxy.scrollTo(state.workerChat.last?.id, anchor: .bottom) }
                }
                .onAppear { proxy.scrollTo(state.workerChat.last?.id, anchor: .bottom) }
            }
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(Talk.workerPhrases.enumerated()), id: \.offset) { i, p in
                    Button { send(p) } label: {
                        VStack(spacing: 6) {
                            Image(systemName: p.symbol).font(.title3)
                                .foregroundStyle(p.urgent ? Theme.red : Theme.accent)
                            Text(p.local(lang)).font(.caption.weight(.semibold)).foregroundStyle(.primary)
                                .lineLimit(2).multilineTextAlignment(.center).minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity, minHeight: 66)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 20, style: .continuous))
                    .demo("wchat.quick.\(i)") { send(p) }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 10)
        }
        .screen()
        .navigationTitle(tx("Messages", "Tin nhắn", lang))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func send(_ p: QuickPhrase) {
        withAnimation(.smooth) {
            state.send(to: state.me.id, ko: p.ko, vi: p.vi, en: p.en, fromOwner: false, urgent: p.urgent)
        }
    }
}

// MARK: - 마주 보고 말하기

struct FaceToFaceView: View {
    @Environment(AppState.self) private var state
    @State private var shown = 0
    @State private var listening: Bool? = nil   // true: 사장님 쪽, false: 근로자 쪽

    private var script: [FaceLine] { Talk.faceScript(state.workplace) }
    private var lines: [FaceLine] { Array(script.prefix(shown)) }
    private var nextIsOwner: Bool? { shown < script.count ? script[shown].fromOwner : nil }
    private var workerLang: Lang { state.site.workers.first?.lang ?? .vi }

    var body: some View {
        VStack(spacing: 0) {
            half(owner: false)
                .rotationEffect(.degrees(180))
            HStack {
                Text("마주 보고 말하기").font(.caption.weight(.bold)).foregroundStyle(.secondary)
                Spacer()
                Button { state.faceToFace = false } label: {
                    Image(systemName: "xmark").font(.headline).foregroundStyle(.primary).frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)
                .demo("face.close") { state.faceToFace = false }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 6)
            half(owner: true)
        }
        .background(AppBackground().ignoresSafeArea())
    }

    private func half(owner: Bool) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text(owner ? "한국어" : workerLang.native).font(.subheadline.weight(.bold)).foregroundStyle(Theme.accent)
                Spacer()
            }
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, l in
                        let mine = l.fromOwner == owner
                        let text = owner ? l.ko : l.local(workerLang)
                        HStack {
                            if mine { Spacer(minLength: 40) }
                            Text(text)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(mine ? Color.white : Color.primary)
                                .padding(.horizontal, 14).padding(.vertical, 10)
                                .background(mine ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Color.white.opacity(0.9)),
                                            in: .rect(cornerRadius: 20, style: .continuous))
                            if !mine { Spacer(minLength: 40) }
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                }
            }
            .defaultScrollAnchor(.bottom)
            micButton(owner: owner)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxHeight: .infinity)
        .glassEffect(.regular, in: .rect(cornerRadius: 30, style: .continuous))
        .padding(.horizontal, 10)
        .demo(owner ? "face.half.owner" : "face.half.worker")
    }

    private func micButton(owner: Bool) -> some View {
        let active = listening == owner
        let enabled = nextIsOwner == owner && listening == nil
        return Button { speak(owner: owner) } label: {
            HStack(spacing: 10) {
                Image(systemName: active ? "waveform" : "mic.fill")
                    .symbolEffect(.variableColor.iterative, isActive: active)
                Text(active ? (owner ? "듣는 중…" : tx("Listening…", "Đang nghe…", workerLang))
                            : (owner ? "눌러서 말하기" : tx("Tap to speak", "Nhấn để nói", workerLang)))
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(.vertical, 12)
            .background(active ? Theme.red : (enabled ? Theme.accent : Theme.gray.opacity(0.5)), in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .demo(owner ? "face.owner" : "face.worker") { speak(owner: owner) }
    }

    private func speak(owner: Bool) {
        guard nextIsOwner == owner, listening == nil else { return }
        withAnimation(.smooth) { listening = owner }
        Task {
            try? await Task.sleep(for: .seconds(1.3))
            withAnimation(.smooth) { shown += 1; listening = nil }
        }
    }
}
