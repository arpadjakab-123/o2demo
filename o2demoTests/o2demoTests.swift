import Testing
import Foundation
@testable import o2demo

struct ScratchCardLogicTests {
    @Test func scratchRevealsCode() async {
        let generator = StubCodeGenerator(code: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!)
        let service = StubActivationService { _ in true }
        let viewModel = ScratchCardViewModel(activationService: service, codeGenerator: generator)
        await viewModel.scratch()
        #expect(viewModel.cardState == .scratched(code: generator.code.uuidString))
    }

    @Test func scratchCancelsWhenTaskIsCancelled() async throws {
        let generator = StubCodeGenerator(code: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!)
        let service = StubActivationService { _ in true }
        let viewModel = ScratchCardViewModel(activationService: service, codeGenerator: generator)
        let task = Task {
            await viewModel.scratch()
        }
        try await Task.sleep(nanoseconds: 50_000_000)
        task.cancel()
        try await Task.sleep(nanoseconds: 200_000_000)
        let state = await MainActor.run { viewModel.cardState }
        #expect(state == .unscratched)
    }

    @Test func activationSucceedsForSupportedVersion() async throws {
        let uuid = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let generator = StubCodeGenerator(code: uuid)
        let service = StubActivationService { code in
            #expect(code == uuid.uuidString)
            return true
        }
        let viewModel = ScratchCardViewModel(activationService: service, codeGenerator: generator)
        await viewModel.scratch()
        try await viewModel.activate()
        let state = await MainActor.run { viewModel.cardState }
        #expect(state == .activated(code: uuid.uuidString))
    }

    @Test func activationFailsForUnsupportedVersion() async {
        let generator = StubCodeGenerator(code: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!)
        let service = StubActivationService { _ in false }
        let viewModel = ScratchCardViewModel(activationService: service, codeGenerator: generator)
        await viewModel.scratch()
        do {
            try await viewModel.activate()
        } catch {
            #expect((error as? ActivationError) == .unsupportedVersion)
        }
        let state = await MainActor.run { viewModel.cardState }
        #expect(state == .scratched(code: generator.code.uuidString))
    }
}

struct StubActivationService: ActivationServicing {
    let handler: (String) async throws -> Bool

    init(handler: @escaping (String) async throws -> Bool) {
        self.handler = handler
    }

    func send(code: String) async throws -> Bool {
        try await handler(code)
    }
}

struct StubCodeGenerator: CodeGenerating {
    var code: UUID

    func generate() -> UUID {
        code
    }
}
