import SwiftUI

struct ScratchView: View {
    @EnvironmentObject private var viewModel: ScratchCardViewModel
    @State private var scratchTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 24) {
            if viewModel.isScratching {
                ProgressView("Scratching...")
            } else if let code = viewModel.cardState.code {
                Text(code)
                    .font(.title3)
                    .fontDesign(.monospaced)
                    .textSelection(.enabled)
            } else {
                Text("Card is ready to scratch")
            }
            Button(viewModel.isScratching ? "Scratching..." : "Scratch Card") {
                startScratching()
            }
            .disabled(!viewModel.canScratch)
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .onDisappear {
            if viewModel.isScratching {
                scratchTask?.cancel()
            }
            scratchTask = nil
        }
    }

    private func startScratching() {
        scratchTask?.cancel()
        scratchTask = Task {
            await viewModel.scratch()
        }
    }
}
