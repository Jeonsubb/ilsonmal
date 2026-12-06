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
            case .owner: OwnerTabs()
            case .worker: WorkerTabs()
            case .agency: NavigationStack { AgencyView() }
            }
        }
        .animation(.smooth, value: state.role)
    }
}

struct RoleSwitchButton: View {
    @Environment(AppState.self) private var state
    var body: some View {
        Button {
            state.role = .none
        } label: {
            Image(systemName: "arrow.left.arrow.right")
        }
        .accessibilityLabel("사용자 바꾸기")
    }
}
