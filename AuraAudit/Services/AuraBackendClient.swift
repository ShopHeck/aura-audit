import Foundation

struct BackendHealth: Decodable, Equatable {
    let ok: Bool
    let environment: String
    let services: BackendServiceStatus
}

struct BackendServiceStatus: Decodable, Equatable {
    let d1: Bool
    let kv: Bool
    let r2: Bool
    let aiGateway: Bool
}

enum BackendClientError: Error, Equatable, LocalizedError {
    case notConfigured
    case invalidResponse
    case server(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            "Backend URL is not configured."
        case .invalidResponse:
            "Backend returned an unreadable response."
        case .server(let statusCode):
            "Backend returned HTTP \(statusCode)."
        }
    }
}

protocol AuraBackendServicing {
    func health() async throws -> BackendHealth
    func modes() async throws -> [AuditMode]
    func createAudit(_ request: BackendAuditRequest) async throws -> AuraAuditResult
}

struct CloudflareAuraBackendClient: AuraBackendServicing {
    private let configuration: BackendConfiguration
    private let session: URLSession
    private let decoder: JSONDecoder

    init(
        configuration: BackendConfiguration = .app,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.configuration = configuration
        self.session = session
        self.decoder = decoder
    }

    func health() async throws -> BackendHealth {
        try await get("/v1/health", as: BackendHealth.self)
    }

    func modes() async throws -> [AuditMode] {
        let response = try await get("/v1/modes", as: ModesResponse.self)
        return response.modes
    }

    func createAudit(_ request: BackendAuditRequest) async throws -> AuraAuditResult {
        let response = try await post("/v1/audits", body: request, as: BackendAuditResponse.self)
        return response.result.auditResult
    }

    private func get<Response: Decodable>(_ path: String, as type: Response.Type) async throws -> Response {
        var request = try request(path: path)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        return try await send(request, as: type)
    }

    private func post<RequestBody: Encodable, Response: Decodable>(
        _ path: String,
        body: RequestBody,
        as type: Response.Type
    ) async throws -> Response {
        var request = try request(path: path)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        return try await send(request, as: type)
    }

    private func request(path: String) throws -> URLRequest {
        guard let baseURL = configuration.baseURL else {
            throw BackendClientError.notConfigured
        }

        guard let url = URL(string: path, relativeTo: baseURL)?.absoluteURL else {
            throw BackendClientError.invalidResponse
        }

        return URLRequest(url: url)
    }

    private func send<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw BackendClientError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw BackendClientError.server(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw BackendClientError.invalidResponse
        }
    }
}

struct UnconfiguredBackendClient: AuraBackendServicing {
    func health() async throws -> BackendHealth {
        throw BackendClientError.notConfigured
    }

    func modes() async throws -> [AuditMode] {
        throw BackendClientError.notConfigured
    }

    func createAudit(_ request: BackendAuditRequest) async throws -> AuraAuditResult {
        throw BackendClientError.notConfigured
    }
}

private struct ModesResponse: Decodable {
    let modes: [AuditMode]
}

struct BackendAuditRequest: Encodable, Equatable {
    let installId: String
    let mode: String
    let imageBase64: String
    let imageMimeType: String

    init(installId: String, mode: String = "classic", imageData: Data) {
        self.installId = installId
        self.mode = mode
        self.imageBase64 = imageData.base64EncodedString()
        self.imageMimeType = AuditImageMimeType.detect(imageData).rawValue
    }
}

private enum AuditImageMimeType: String {
    case jpeg = "image/jpeg"
    case png = "image/png"
    case heic = "image/heic"

    static func detect(_ data: Data) -> AuditImageMimeType {
        if data.starts(with: [0x89, 0x50, 0x4E, 0x47]) {
            return .png
        }

        if data.starts(with: [0xFF, 0xD8, 0xFF]) {
            return .jpeg
        }

        if data.count > 12,
           let marker = String(data: data[4..<12], encoding: .ascii),
           marker.contains("ftyp") {
            return .heic
        }

        return .jpeg
    }
}

private struct BackendAuditResponse: Decodable {
    let auditId: String
    let result: BackendAuraAuditResult
}

private struct BackendAuraAuditResult: Decodable {
    let title: String
    let subtitle: String
    let signals: [String]
    let dailyQuest: String
    let sharePrompt: String
    let palette: [AuraPaletteColor]

    var auditResult: AuraAuditResult {
        AuraAuditResult(
            title: title,
            subtitle: subtitle,
            palette: normalizedPalette,
            signals: signals,
            dailyQuest: dailyQuest,
            sharePrompt: sharePrompt
        )
    }

    private var normalizedPalette: [AuraPaletteColor] {
        if palette.count == 3 {
            return palette
        }

        return AuraAuditResult.fixture.palette
    }
}
