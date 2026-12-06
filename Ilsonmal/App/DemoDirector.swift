import SwiftUI
import UIKit

/// 시연 영상 촬영용 자동 재생. 실행 인자 `-autoplay owner|worker|hours|agency` 일 때만 동작한다.
/// 화면 위에 손가락 표시를 띄우고, 정해진 시각에 버튼을 누른 것과 같은 동작을 실행한다.
@MainActor
@Observable
final class DemoDirector {
    static let shared = DemoDirector()

    struct Fire: Equatable { let id: String; let n: Int }
    struct Scroll: Equatable { let target: String; let edge: Edge?; let y: CGFloat; let n: Int }

    @ObservationIgnored var frames: [String: CGRect] = [:]
    var touch: CGPoint? = nil
    var pressed = false
    var fired: Fire? = nil
    var scroll: Scroll? = nil
    @ObservationIgnored private var count = 0
    @ObservationIgnored private var window: UIWindow?

    var isOn: Bool { UserDefaults.standard.string(forKey: "autoplay") != nil }

    func fire(_ id: String) { count += 1; fired = Fire(id: id, n: count) }

    func scrollTo(_ target: String, edge: Edge?, y: CGFloat = 0) {
        count += 1; scroll = Scroll(target: target, edge: edge, y: y, n: count)
    }

    func installOverlay() {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .alert + 1
        let host = UIHostingController(rootView: TouchOverlay())
        host.view.backgroundColor = .clear
        w.rootViewController = host
        w.isUserInteractionEnabled = false
        w.isHidden = false
        window = w
    }

    // MARK: 손가락

    private func pause(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }

    func tap(at p: CGPoint, _ action: () -> Void) async {
        withAnimation(.easeOut(duration: 0.18)) { touch = p; pressed = false }
        await pause(0.28)
        withAnimation(.easeOut(duration: 0.12)) { pressed = true }
        await pause(0.12)
        action()
        await pause(0.16)
        withAnimation(.easeOut(duration: 0.12)) { pressed = false }
        await pause(0.22)
        withAnimation(.easeIn(duration: 0.25)) { touch = nil }
    }

    /// 등록된 버튼 위치를 누른다. unit은 버튼 안 상대 위치.
    func tap(_ id: String, unit: UnitPoint = .center) async {
        let r = frames[id] ?? .zero
        let p = CGPoint(x: r.minX + r.width * unit.x, y: r.minY + r.height * unit.y)
        await tap(at: p) { fire(id) }
    }

    func type(_ text: String, into set: (String) -> Void, cps: Double = 26) async {
        var s = ""
        for ch in text {
            s.append(ch); set(s)
            await pause(1 / cps)
        }
    }

    // MARK: 대본

    func run(_ name: String, state: AppState) async {
        installOverlay()
        let start = ContinuousClock.now
        func at(_ t: Double) async {
            let target = start + .seconds(t)
            try? await Task.sleep(until: target, clock: .continuous)
        }
        // 탭바 버튼 위치 (iPhone 17 Pro, 402×874pt)
        func tab(_ i: Int, of n: Int) -> CGPoint {
            n == 4 ? CGPoint(x: [74, 158, 243, 328][i], y: 822) : CGPoint(x: [140, 201, 263][i], y: 822)
        }

        switch name {
        case "owner":
            state.composeText = ""
            await at(1.6); await tap("role.owner")
            await at(4.0); await tap("biz.shop")
            await at(19.4); await tap("att.permit")
            await at(27.0); await tap("close")
            await at(28.0)
            state.composeText = ""; state.card = nil; state.sentAt = nil
            await tap(at: tab(1, of: 4)) { state.ownerTab = .compose }
            await at(29.2); await type(state.site.sample) { state.composeText = $0 }
            await at(33.2); await tap("compose.make")
            await at(35.6); await tap("compose.lang", unit: UnitPoint(x: 0.76, y: 0.5))
            await at(37.4); scrollTo("compose", edge: .bottom)
            await at(38.6); await tap("compose.send")
            await at(42.8); scrollTo("compose", edge: .top)
            await at(43.6)
            withAnimation(.smooth) { state.card = nil; state.sentAt = nil }
            await type(state.site.unknownSample, into: { state.composeText = $0 }, cps: 14)
            await at(46.2); await tap("compose.make")
            await at(47.2); scrollTo("compose", edge: .bottom)

        case "worker":
            await at(7.0); await tap("worker.listen")
            await at(11.6); scrollTo("workerToday", edge: .bottom)
            await at(15.6); await tap("ack.confused")
            await at(18.4); await tap("interp.call0")
            await at(21.0); await tap("close")
            await at(21.8); await tap(at: tab(1, of: 3)) { state.workerTab = .clock }
            await at(23.6); await tap("clock.start")
            await at(26.0); await tap("clock.break")

        case "hours":
            await at(3.4); await tap("pay.s2")
            await at(5.8); await tap("pay.lang", unit: UnitPoint(x: 0.75, y: 0.5))

        case "agency":
            await at(4.6); scrollTo("agency", edge: nil, y: 330)
            await at(7.6); await tap("griev.0")

        default: break
        }
    }
}

struct TouchOverlay: View {
    @State private var d = DemoDirector.shared
    var body: some View {
        ZStack {
            Color.clear
            if let p = d.touch {
                Circle()
                    .fill(Color.white.opacity(0.55))
                    .overlay(Circle().stroke(Color.black.opacity(0.18), lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                    .frame(width: 46, height: 46)
                    .scaleEffect(d.pressed ? 0.78 : 1)
                    .position(p)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// 버튼 위치를 기록하고, 자동 재생이 누르면 같은 동작을 실행한다.
struct DemoHook: ViewModifier {
    let id: String
    let action: () -> Void
    @State private var d = DemoDirector.shared

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { DemoDirector.shared.frames[id] = $0 }
            .onChange(of: d.fired) { _, f in if f?.id == id { action() } }
    }
}

struct DemoScroll: ViewModifier {
    let target: String
    @State private var d = DemoDirector.shared
    @State private var pos = ScrollPosition(edge: .top)

    func body(content: Content) -> some View {
        content
            .scrollPosition($pos)
            .onChange(of: d.scroll) { _, s in
                guard let s, s.target == target else { return }
                withAnimation(.smooth(duration: 0.9)) {
                    if let e = s.edge { pos.scrollTo(edge: e) } else { pos.scrollTo(y: s.y) }
                }
            }
    }
}

extension View {
    func demo(_ id: String, _ action: @escaping () -> Void = {}) -> some View { modifier(DemoHook(id: id, action: action)) }
    func demoScroll(_ target: String) -> some View { modifier(DemoScroll(target: target)) }
}
