import SwiftUI

enum ScreenDestination: Hashable {
    case scratch
    case activate
}

struct MainView: View {
    @EnvironmentObject private var viewModel: ScratchCardViewModel
    @State private var path: [ScreenDestination] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 24) {
                Text(viewModel.cardState.label)
                    .font(.title)
                if let code = viewModel.cardState.code {
                    Text(code)
                        .font(.body)
                        .fontDesign(.monospaced)
                        .textSelection(.enabled)
                }
                Button("Go to Scratch Screen") {
                    path.append(.scratch)
                }
                .buttonStyle(.bordered)
                Button("Go to Activation Screen") {
                    path.append(.activate)
                }
                .buttonStyle(.bordered)
                if case ScratchCardState.activated = viewModel.cardState {
                    Button("Reset") {
                        viewModel.reset()
                    }
                    .foregroundStyle(Color(.red))
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .navigationDestination(for: ScreenDestination.self) { destination in
                switch destination {
                case .scratch:
                    ScratchView()
                case .activate:
                    ActivationView()
                }
            }
        }
    }
}
