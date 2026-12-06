import SwiftUI

@main
struct IlsonmalApp: App {
    @State private var state = AppState.fromLaunchArguments()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(state)
                .tint(Theme.accent)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        Group {
            switch state.role {
            case .none: RolePickerView()
            case .owner:
                if state.ownerReady { OwnerTabs() } else { OwnerSignupFlow() }
            case .worker:
                if state.workerJoined { WorkerTabs() } else { WorkerJoinFlow() }
            case .agency:
                if state.agencyIn { NavigationStack { AgencyView() } } else { AgencyLoginView() }
            }
        }
        .animation(.smooth, value: state.role)
        .animation(.smooth, value: state.ownerReady)
        .animation(.smooth, value: state.workerJoined)
        .animation(.smooth, value: state.agencyIn)
        .task {
            guard let name = UserDefaults.standard.string(forKey: "autoplay") else { return }
            let delay = UserDefaults.standard.double(forKey: "autoplayDelay")
            try? await Task.sleep(for: .seconds(delay > 0 ? delay : 3))
            await DemoDirector.shared.run(name, state: state)
        }
    }
}
