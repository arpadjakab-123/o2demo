import SwiftUI

struct ActivationView: View {
    @EnvironmentObject private var viewModel: ScratchCardViewModel
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            if let code = viewModel.cardState.code {
                Text(code)
                    .textSelection(.enabled)
            } else {
                Text("Scratch the card to reveal a code")
            }
            if viewModel.isActivating {
                ProgressView("Activating...")
            }
            Button(viewModel.isActivating ? "Activating..." : "Activate Card") {
                startActivation()
            }
            .disabled(!viewModel.canActivate)
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .alert("Activation Failed", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func startActivation() {
        guard !viewModel.isActivating else { return }
        Task {
            do {
                try await viewModel.activate()
            } catch {
                await MainActor.run {
                    errorMessage = (error as? ActivationError)?.message ?? error.localizedDescription
                }
            }
        }
    }
}
