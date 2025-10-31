import Foundation

protocol CodeGenerating {
    func generate() -> UUID
}

struct CodeGenerator: CodeGenerating {
    func generate() -> UUID {
        UUID()
    }
}
