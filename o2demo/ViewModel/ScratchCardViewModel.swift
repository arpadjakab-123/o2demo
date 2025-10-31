import Foundation
import Combine

enum ScratchCardState: Equatable {
    case unscratched
    case scratched(code: String)
    case activated(code: String)
}

extension ScratchCardState {
    var code: String? {
        switch self {
        case .unscratched:
            return nil
        case let .scratched(code), let .activated(code):
            return code
        }
    }

    var label: String {
        switch self {
        case .unscratched:
            return "Unscratched"
        case .scratched:
            return "Scratched"
        case .activated:
            return "Activated"
        }
    }
    
    var canScratch: Bool {
        switch self {
        case .unscratched:
            return true
        default:
            return false
        }
    }

    var canActivate: Bool {
        switch self {
        case .scratched:
            return true
        default:
            return false
        }
    }
}

final class ScratchCardViewModel: ObservableObject {
    @Published private(set) var cardState: ScratchCardState = .unscratched
    @Published private(set) var isScratching = false
    @Published private(set) var isActivating = false

    private let activationService: ActivationServicing
    private let codeGenerator: CodeGenerating
    private let scratchDelay: UInt64 = 2_000_000_000

    init(activationService: ActivationServicing, codeGenerator: CodeGenerating) {
        self.activationService = activationService
        self.codeGenerator = codeGenerator
    }
    
    var canScratch: Bool {
        cardState.canScratch && !isScratching
    }
    
    var canActivate: Bool {
        cardState.canActivate && !isActivating
    }
    
    func scratch() async {
        guard canScratch else { return }
        isScratching = true
        defer { isScratching = false }
        do {
            try await Task.sleep(nanoseconds: scratchDelay)
            let code = codeGenerator.generate().uuidString
            cardState = .scratched(code: code)
        } catch {
            print(error)
        }
    }

    func activate() async throws {
        guard canActivate, case let .scratched(code) = cardState else { return }
        isActivating = true
        defer { isActivating = false }
        let isVersionSupported = try await activationService.send(code: code)
        if isVersionSupported {
            cardState = .activated(code: code)
        } else {
            throw ActivationError.unsupportedVersion
        }
    }
    
    func reset() {
        cardState = .unscratched
        isActivating = false
        isScratching = false
    }
}
