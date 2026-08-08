import Foundation

enum BackendModeSource: Equatable {
    case backend
    case localFallback
}

enum BackendStatusKind: Equatable {
    case notChecked
    case checking
    case connected
    case mockFallback
    case unavailable
}

struct BackendConnectionStatus: Equatable {
    let kind: BackendStatusKind
    let message: String
    let environment: String?

    static let notChecked = BackendConnectionStatus(
        kind: .notChecked,
        message: "Backend has not been checked yet.",
        environment: nil
    )

    static let checking = BackendConnectionStatus(
        kind: .checking,
        message: "Checking Cloudflare backend...",
        environment: nil
    )

    static let mockFallback = BackendConnectionStatus(
        kind: .mockFallback,
        message: "Using local mock modes. Add a Worker URL to enable backend mode.",
        environment: nil
    )

    static func connected(environment: String) -> BackendConnectionStatus {
        BackendConnectionStatus(
            kind: .connected,
            message: "Connected to Cloudflare backend.",
            environment: environment
        )
    }

    static func unavailable(error: Error) -> BackendConnectionStatus {
        BackendConnectionStatus(
            kind: .unavailable,
            message: "Backend unavailable. Using local mock modes. \(error.localizedDescription)",
            environment: nil
        )
    }
}

struct BackendModeSnapshot: Equatable {
    let modes: [AuditMode]
    let source: BackendModeSource
    let status: BackendConnectionStatus
}

struct BackendModeProvider {
    private let client: any AuraBackendServicing

    init(client: any AuraBackendServicing) {
        self.client = client
    }

    func load() async -> BackendModeSnapshot {
        do {
            let loadedHealth = try await client.health()
            let loadedModes = try await client.modes()

            guard !loadedModes.isEmpty else {
                return BackendModeSnapshot(
                    modes: AuditMode.localFallbacks,
                    source: .localFallback,
                    status: .mockFallback
                )
            }

            return BackendModeSnapshot(
                modes: loadedModes,
                source: .backend,
                status: .connected(environment: loadedHealth.environment)
            )
        } catch BackendClientError.notConfigured {
            return BackendModeSnapshot(
                modes: AuditMode.localFallbacks,
                source: .localFallback,
                status: .mockFallback
            )
        } catch {
            return BackendModeSnapshot(
                modes: AuditMode.localFallbacks,
                source: .localFallback,
                status: .unavailable(error: error)
            )
        }
    }
}
