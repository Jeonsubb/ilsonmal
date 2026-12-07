import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - 입력 상태 (자동 시연에서도 채울 수 있게 AppState 밖에 둔다)

@Observable
final class SignupDraft {
    static let shared = SignupDraft()
    var step = 0
    var loginOnly = false
    var phone = ""
    var codeSent = false
    var code = ""
    var storeName = ""
    var ownerName = ""
    var regNo = ""
    var address = ""
    var terms = [false, false, false]
    // 근로자
    var wStep = 0
    var wLang: Lang = .vi
    var invite = ""
    var wPhone = ""
    var wCodeSent = false
    var wCode = ""
    // 기관
    var agencyID = ""
    var agencyPW = ""

    func reset() {
        step = 0; loginOnly = false; phone = ""; codeSent = false; code = ""
        storeName = ""; ownerName = ""; regNo = ""; address = ""; terms = [false, false, false]
        wStep = 0; invite = ""; wPhone = ""; wCodeSent = false; wCode = ""
        agencyID = ""; agencyPW = ""
    }
}

// MARK: - 공통 부품

struct FlowHeader: View {
    let step: Int
    let total: Int
    let back: () -> Void
    var body: some View {
        HStack(spacing: 14) {
            Button(action: back) {
                Image(systemName: "chevron.left").font(.headline).foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            HStack(spacing: 6) {
                ForEach(0..<total, id: \.self) { i in
                    Capsule().fill(i <= step ? Theme.accent : Color.primary.opacity(0.1))
                        .frame(height: 5)
                }
            }
        }
    }
}

struct FlowTitle: View {
    let title: String
    var sub: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 28, weight: .heavy)).fixedSize(horizontal: false, vertical: true)
            if let sub { Text(sub).font(.subheadline).foregroundStyle(.secondary) }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LabeledField: View {
    let label: String
    @Binding var text: String
    var placeholder = ""
    var keyboard: UIKeyboardType = .default
    var trailing: AnyView? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            HStack {
                TextField(placeholder, text: $text)
                    .font(.title3.weight(.semibold))
                    .keyboardType(keyboard)
                if let trailing { trailing }
            }
        }
        .glassCard(radius: 22, padding: 14)
    }
}

/// 인증번호 · 초대 코드 6칸
struct CodeBoxes: View {
    let code: String
    var count = 6
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                let ch = i < code.count ? String(code[code.index(code.startIndex, offsetBy: i)]) : ""
                Text(ch)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .glassEffect(i == code.count ? .regular.tint(Theme.accent.opacity(0.18)) : .regular,
                                 in: .rect(cornerRadius: 16, style: .continuous))
            }
        }
    }
}

struct QRImage: View {
    let text: String
    var body: some View {
        if let cg = Self.make(text) {
            Image(decorative: cg, scale: 1).interpolation(.none).resizable().scaledToFit()
        } else {
            Color.clear
        }
    }
    static func make(_ text: String) -> CGImage? {
        let f = CIFilter.qrCodeGenerator()
        f.message = Data(text.utf8)
        f.correctionLevel = "M"
        guard let out = f.outputImage?.transformed(by: CGAffineTransform(scaleX: 10, y: 10)) else { return nil }
        return CIContext().createCGImage(out, from: out.extent)
    }
}

struct PrimaryButton: View {
    let title: String
    var symbol: String? = nil
    var enabled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Group {
                if let symbol { Label(title, systemImage: symbol) } else { Text(title) }
            }
            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
        }
        .buttonStyle(.glassProminent)
        .controlSize(.large)
        .disabled(!enabled)
    }
}

// MARK: - 사장님 가입

struct OwnerSignupFlow: View {
    @Environment(AppState.self) private var state
    @State private var d = SignupDraft.shared

    private let types: [(Workplace, String, String, String)] = [
        (.shop, "음식점 · 카페 · 편의점", "유학생 · 재외동포 알바", "fork.knife"),
        (.farm, "농가 · 어가", "계절근로자", "leaf.fill"),
        (.factory, "제조 · 조선 협력사", "고용허가 근로자", "shippingbox.fill")
    ]

    var body: some View {
        VStack(spacing: 18) {
            FlowHeader(step: d.loginOnly ? 1 : d.step, total: d.loginOnly ? 2 : 5) { back() }
            Group {
                switch d.step {
                case 0: typeStep
                case 1: phoneStep
                case 2: storeStep
                case 3: termsStep
                default: inviteStep
                }
            }
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .move(edge: .leading).combined(with: .opacity)))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(AppBackground().ignoresSafeArea())
        .animation(.smooth, value: d.step)
        .animation(.smooth, value: d.codeSent)
    }

    private func back() {
        if d.step == 0 || (d.loginOnly && d.step == 1) { d.reset(); state.role = .none; return }
        d.step -= 1
    }

    private func pick(_ w: Workplace) {
        state.workplace = w
        let s = DemoData.site(w)
        d.storeName = s.name; d.ownerName = s.owner
        d.regNo = ["shop": "409-12-58231", "farm": "1187-4402-31", "factory": "411-81-30927"][w.rawValue] ?? ""
        d.address = s.place
        d.step = 1
    }

    // 1. 업종
    private var typeStep: some View {
        VStack(spacing: 16) {
            FlowTitle(title: "어떤 일터인가요?", sub: "업종에 맞는 용어집과 체류 규정을 켜 드려요")
            GlassEffectContainer(spacing: 12) {
                VStack(spacing: 12) {
                    ForEach(types, id: \.0) { it in
                        Button { pick(it.0) } label: {
                            HStack(spacing: 16) {
                                Pictogram(symbol: it.3, size: 58)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(it.1).font(.title3.weight(.bold)).foregroundStyle(.primary)
                                    Label(it.2, systemImage: "person.2.fill").font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").font(.headline).foregroundStyle(.tertiary)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
                        .demo("su.type.\(it.0.rawValue)") { pick(it.0) }
                    }
                }
            }
        }
    }

    // 2. 휴대폰 인증
    private var phoneStep: some View {
        VStack(spacing: 14) {
            FlowTitle(title: d.loginOnly ? "휴대폰 번호로 로그인" : "휴대폰 번호를 확인할게요",
                      sub: "문자로 받은 인증번호 6자리를 넣어 주세요")
            LabeledField(label: "휴대폰 번호", text: $d.phone, placeholder: "010-0000-0000", keyboard: .phonePad,
                         trailing: AnyView(
                            Button(d.codeSent ? "다시 받기" : "인증번호 받기") { sendCode() }
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(d.phone.count >= 12 ? Theme.accent : .secondary)
                                .disabled(d.phone.count < 12)
                                .demo("su.phone.send") { sendCode() }))
            if d.codeSent {
                VStack(alignment: .leading, spacing: 8) {
                    CodeBoxes(code: d.code)
                    HStack {
                        Text("인증번호를 보냈어요").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Text("2:51").font(.caption.weight(.semibold)).monospacedDigit().foregroundStyle(Theme.orange)
                    }
                    .padding(.horizontal, 4)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "확인", enabled: d.code.count == 6) { verify() }
                .demo("su.phone.verify") { verify() }
                .padding(.bottom, 8)
        }
    }

    private func sendCode() { withAnimation(.smooth) { d.codeSent = true } }

    private func verify() {
        state.phone = d.phone
        if d.loginOnly {
            state.ownerReady = true; state.save(); d.reset()
        } else {
            d.step = 2
        }
    }

    // 3. 일터 정보
    private var storeStep: some View {
        VStack(spacing: 12) {
            FlowTitle(title: "일터 정보를 알려 주세요", sub: "근로자에게 보이는 이름과 주소예요")
            LabeledField(label: "일터 이름", text: $d.storeName)
            LabeledField(label: "대표자", text: $d.ownerName)
            LabeledField(label: state.workplace == .farm ? "농업경영체 등록번호" : "사업자등록번호", text: $d.regNo, keyboard: .numberPad)
            LabeledField(label: "주소", text: $d.address,
                         trailing: AnyView(Image(systemName: "magnifyingglass").font(.headline).foregroundStyle(Theme.accent)))
            Spacer(minLength: 0)
            PrimaryButton(title: "다음", enabled: !d.storeName.isEmpty) { d.step = 3 }
                .demo("su.store.next") { d.step = 3 }
                .padding(.bottom, 8)
        }
    }

    // 4. 약관
    private var termsStep: some View {
        let titles = ["(필수) 서비스 이용약관", "(필수) 개인정보 수집·이용 동의", "(선택) 새 기능·지원사업 소식 받기"]
        return VStack(spacing: 14) {
            FlowTitle(title: "약관에 동의해 주세요")
            Button { toggleAll() } label: {
                HStack(spacing: 12) {
                    Image(systemName: d.terms.allSatisfy { $0 } ? "checkmark.circle.fill" : "circle")
                        .font(.title2).foregroundStyle(d.terms.allSatisfy { $0 } ? Theme.accent : .secondary)
                    Text("모두 동의").font(.title3.weight(.bold)).foregroundStyle(.primary)
                    Spacer()
                }
                .glassCard(radius: 22, padding: 16)
            }
            .buttonStyle(.plain)
            .demo("su.terms.all") { toggleAll() }
            GlassList {
                ForEach(0..<3, id: \.self) { i in
                    Button { d.terms[i].toggle() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark").font(.subheadline.weight(.bold))
                                .foregroundStyle(d.terms[i] ? Theme.accent : Color.secondary.opacity(0.4))
                            Text(titles[i]).font(.subheadline).foregroundStyle(.primary)
                            Spacer()
                            Text("보기").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)
                    if i < 2 { Divider().opacity(0.35) }
                }
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "가입 완료", enabled: d.terms[0] && d.terms[1]) { finishSignup() }
                .demo("su.terms.done") { finishSignup() }
                .padding(.bottom, 8)
        }
    }

    private func toggleAll() {
        let on = !d.terms.allSatisfy { $0 }
        withAnimation(.smooth) { d.terms = [on, on, on] }
    }

    private func finishSignup() {
        state.storeName = d.storeName == state.site.name ? nil : d.storeName
        d.step = 4
    }

    // 5. 근로자 초대
    private var inviteStep: some View {
        VStack(spacing: 14) {
            FlowTitle(title: "함께 일할 사람을 초대해 주세요", sub: "근로자는 이 코드만 넣으면 들어와요. 비밀번호는 없어요.")
            InviteCard(code: state.site.inviteCode, name: state.displayName)
            Spacer(minLength: 0)
            PrimaryButton(title: "시작하기") { start() }
                .demo("su.invite.start") { start() }
                .padding(.bottom, 8)
        }
    }

    private func start() {
        withAnimation(.smooth) { state.ownerReady = true }
        state.save()
        d.reset()
    }
}

struct InviteCard: View {
    let code: String
    let name: String
    var body: some View {
        VStack(spacing: 16) {
            QRImage(text: "ilsonmal://join/\(code)")
                .frame(width: 170, height: 170)
                .padding(12)
                .background(.white, in: .rect(cornerRadius: 22, style: .continuous))
            VStack(spacing: 4) {
                Text("초대 코드").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Text(code.map(String.init).joined(separator: " "))
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.accent)
                Text(name).font(.subheadline.weight(.semibold))
            }
            HStack(spacing: 10) {
                Button {} label: {
                    Label("문자로 보내기", systemImage: "message.fill").font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                Button {} label: {
                    Label("코드 복사", systemImage: "doc.on.doc.fill").font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.glass)
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard(radius: 30, padding: 20)
    }
}

struct InviteSheet: View {
    @Environment(AppState.self) private var state
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                InviteCard(code: state.site.inviteCode, name: state.displayName)
                HStack(alignment: .top, spacing: 12) {
                    Pictogram(symbol: "person.badge.key.fill", color: Theme.blue, size: 40)
                    Text("근로자는 언어를 고른 뒤 코드를 넣거나 QR을 찍으면 이 일터로 들어와요. 들어오기 전에 사장님이 승인해요.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .glassCard(radius: 22, padding: 14)
            }
            .padding(16)
        }
        .screen()
        .navigationTitle("근로자 초대")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CloseButton() } }
    }
}

// MARK: - 근로자 합류 (모국어 화면)

struct WorkerJoinFlow: View {
    @Environment(AppState.self) private var state
    @State private var d = SignupDraft.shared

    private var target: Site? {
        Workplace.allCases.map(DemoData.site).first { $0.inviteCode == d.invite.uppercased() }
    }
    private func t(_ vi: String, _ en: String) -> String { tx(en, vi, d.wLang) }

    var body: some View {
        VStack(spacing: 18) {
            FlowHeader(step: d.wStep, total: 4) {
                if d.wStep == 0 { d.reset(); state.role = .none } else { d.wStep -= 1 }
            }
            Group {
                switch d.wStep {
                case 0: langStep
                case 1: codeStep
                case 2: confirmStep
                default: phoneStep
                }
            }
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .move(edge: .leading).combined(with: .opacity)))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(AppBackground().ignoresSafeArea())
        .animation(.smooth, value: d.wStep)
        .animation(.smooth, value: d.wCodeSent)
        .environment(\.layoutDirection, d.wStep > 0 && d.wLang.rtl ? .rightToLeft : .leftToRight)
        .onAppear {
            if let ui = state.uiLang, d.wStep == 0 { d.wLang = ui; d.wStep = 1 }
        }
    }

    private var langStep: some View {
        VStack(spacing: 14) {
            FlowTitle(title: "Choose your language", sub: "언어를 골라 주세요 · \(Lang.allCases.count)개 언어")
            ScrollView {
                GlassList {
                    ForEach(Array(Lang.allCases.enumerated()), id: \.element) { i, l in
                        Button { pickLang(l) } label: {
                            HStack(spacing: 14) {
                                Text(l.badge).font(.caption.weight(.heavy)).foregroundStyle(Theme.accent)
                                    .frame(width: 40, height: 40)
                                    .background(Theme.accent.opacity(0.12), in: .circle)
                                Text(l.native).font(.title3.weight(.bold)).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 9)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .demo("wj.lang.\(l.rawValue)") { pickLang(l) }
                        if i < Lang.allCases.count - 1 { Divider().opacity(0.35) }
                    }
                }
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func pickLang(_ l: Lang) {
        d.wLang = l; state.workerLang = l; d.wStep = 1
    }

    private var codeStep: some View {
        VStack(spacing: 14) {
            FlowTitle(title: t("Nhập mã mời", "Enter invite code"), sub: t("Mã chủ gửi qua tin nhắn", "The code your employer sent you"))
            CodeBoxes(code: d.invite)
            Button {} label: {
                Label(t("Quét mã QR", "Scan QR code"), systemImage: "qrcode.viewfinder")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            Spacer(minLength: 0)
            PrimaryButton(title: t("Tiếp", "Next"), enabled: target != nil) { d.wStep = 2 }
                .demo("wj.code.next") { d.wStep = 2 }
                .padding(.bottom, 8)
        }
    }

    private var confirmStep: some View {
        VStack(spacing: 16) {
            FlowTitle(title: t("Vào nơi làm việc này?", "Join this workplace?"))
            if let s = target {
                VStack(spacing: 14) {
                    StoreLogo(workplace: s.workplace, name: s.name, size: 72)
                    Text(s.name).font(.title2.weight(.heavy))
                    Text(s.place).font(.subheadline).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Chip(text: t("Chủ: ", "Owner: ") + s.owner, color: Theme.accent, symbol: "person.fill")
                        Chip(text: s.category, color: Theme.gray)
                    }
                }
                .frame(maxWidth: .infinity)
                .glassCard(radius: 30, padding: 22)
            }
            Spacer(minLength: 0)
            PrimaryButton(title: t("Vào làm", "Join"), symbol: "checkmark") { joinConfirm() }
                .demo("wj.confirm") { joinConfirm() }
                .padding(.bottom, 8)
        }
    }

    private func joinConfirm() {
        if let s = target { state.workerSite = s.workplace }
        d.wStep = 3
    }

    private var phoneStep: some View {
        VStack(spacing: 14) {
            FlowTitle(title: t("Số điện thoại", "Phone number"), sub: t("Để nhận tin nhắn từ chủ", "To get messages from your employer"))
            LabeledField(label: t("Số điện thoại", "Phone number"), text: $d.wPhone, placeholder: "010-0000-0000", keyboard: .phonePad,
                         trailing: AnyView(
                            Button(t("Gửi mã", "Send code")) { withAnimation(.smooth) { d.wCodeSent = true } }
                                .font(.subheadline.weight(.bold)).foregroundStyle(Theme.accent)
                                .demo("wj.phone.send") { withAnimation(.smooth) { d.wCodeSent = true } }))
            if d.wCodeSent {
                CodeBoxes(code: d.wCode).transition(.opacity.combined(with: .move(edge: .top)))
            }
            Spacer(minLength: 0)
            PrimaryButton(title: t("Xác nhận", "Confirm"), enabled: d.wCode.count == 6) { finish() }
                .demo("wj.done") { finish() }
                .padding(.bottom, 8)
        }
    }

    private func finish() {
        state.workerLang = d.wLang
        withAnimation(.smooth) { state.workerJoined = true }
        state.save()
        d.reset()
    }
}

// MARK: - 기관 로그인

struct AgencyLoginView: View {
    @Environment(AppState.self) private var state
    @State private var d = SignupDraft.shared
    @State private var keep = true

    var body: some View {
        VStack(spacing: 16) {
            FlowHeader(step: 0, total: 1) { d.reset(); state.role = .none }
            VStack(spacing: 10) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 30, weight: .semibold)).foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(LinearGradient(colors: [Theme.blue.opacity(0.8), Theme.blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: .rect(cornerRadius: 22))
                Text("기관 담당자 로그인").font(.system(size: 26, weight: .heavy))
                Text("시군 · 농협 · 외국인 지원센터").font(.subheadline).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
            LabeledField(label: "기관 아이디", text: $d.agencyID, placeholder: "아이디")
            VStack(alignment: .leading, spacing: 6) {
                Text("비밀번호").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                SecureField("비밀번호", text: $d.agencyPW).font(.title3.weight(.semibold))
            }
            .glassCard(radius: 22, padding: 14)
            Toggle("로그인 유지", isOn: $keep).font(.subheadline.weight(.semibold)).padding(.horizontal, 6)
            Spacer(minLength: 0)
            PrimaryButton(title: "로그인", enabled: !d.agencyID.isEmpty && !d.agencyPW.isEmpty) { login() }
                .demo("ag.login") { login() }
            Text("기관 계정은 일손말 운영팀이 협약 기관에 발급해요").font(.caption).foregroundStyle(.secondary)
                .padding(.bottom, 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(AppBackground().ignoresSafeArea())
    }

    private func login() {
        withAnimation(.smooth) { state.agencyIn = true }
        state.save()
        d.reset()
    }
}
