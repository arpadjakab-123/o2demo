import SwiftUI

@main
struct o2demoApp: App {
    @StateObject private var viewModel = ScratchCardViewModel(
        activationService: ActivationService(),
        codeGenerator: CodeGenerator()
    )

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(viewModel)
        }
    }
}
