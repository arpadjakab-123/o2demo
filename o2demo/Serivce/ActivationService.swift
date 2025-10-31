import Foundation

enum ActivationError: Error, Equatable {
    case unsupportedVersion
    case invalidURL
    case invalidResponse
    case invalidPayload
}

extension ActivationError {
    var message: String {
        switch self {
        case .unsupportedVersion:
            return "The current iOS version is too low."
        case .invalidURL:
            return "The activation request could not be built."
        case .invalidResponse:
            return "The activation service returned an unexpected response."
        case .invalidPayload:
            return "The activation response could not be interpreted."
        }
    }
}

protocol ActivationServicing {
    func send(code: String) async throws -> Bool
}

struct ActivationService: ActivationServicing {
    private struct VersionResponse: Decodable {
        let ios: String
        var isValid: Bool {
            get throws {
                guard let value = Double(ios) else {
                    throw ActivationError.invalidPayload
                }
                return value > 6.1
            }
        }
    }
    func send(code: String) async throws -> Bool {
        var components = URLComponents(string: "https://api.o2.sk/version")
        components?.queryItems = [URLQueryItem(name: "code", value: code)]
        guard let url = components?.url else {
            throw ActivationError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ActivationError.invalidResponse
        }
        let decoder = JSONDecoder()
        let payload = try decoder.decode(VersionResponse.self, from: data)
        return try payload.isValid
    }
}
