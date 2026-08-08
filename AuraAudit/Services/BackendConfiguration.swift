import Foundation

struct BackendConfiguration: Equatable {
    let baseURL: URL?

    var isConfigured: Bool {
        baseURL != nil
    }

    static var app: BackendConfiguration {
        fromInfoDictionary(Bundle.main.infoDictionary ?? [:])
    }

    static func fromInfoDictionary(_ dictionary: [String: Any]) -> BackendConfiguration {
        let rawValue = dictionary["AURA_BACKEND_BASE_URL"] as? String ?? ""
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            return BackendConfiguration(baseURL: nil)
        }

        let withoutTrailingSlash = trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return BackendConfiguration(baseURL: URL(string: withoutTrailingSlash))
    }
}
