import SwiftUI

enum AuraRoute: Hashable {
    case consent
    case capture
    case loading(AuraPhoto)
    case result
    case settings
}

struct AppRootView: View {
    private let faceValidator: any FaceValidationServicing
    private let auditService: any AuraAuditGenerating
    private let modeProvider: BackendModeProvider

    @State private var path: [AuraRoute] = []
    @State private var latestResult: AuraAuditResult?
    @State private var auditModes = AuditMode.localFallbacks
    @State private var backendStatus = BackendConnectionStatus.notChecked

    init(
        faceValidator: any FaceValidationServicing = MockFaceValidationService(),
        auditService: (any AuraAuditGenerating)? = nil,
        backendClient: any AuraBackendServicing = CloudflareAuraBackendClient()
    ) {
        self.faceValidator = faceValidator
        self.auditService = auditService ?? FallbackAuraAuditService(
            primary: BackendAuraAuditService(client: backendClient),
            fallback: MockAuraAuditService()
        )
        self.modeProvider = BackendModeProvider(client: backendClient)
    }

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(
                modes: auditModes,
                backendStatus: backendStatus,
                onStart: { path.append(.consent) },
                onSettings: { path.append(.settings) }
            )
            .navigationDestination(for: AuraRoute.self) { route in
                switch route {
                case .consent:
                    ConsentView {
                        path.append(.capture)
                    }
                case .capture:
                    PhotoCaptureView { photo in
                        path.append(.loading(photo))
                    }
                case .loading(let photo):
                    LoadingView(
                        photo: photo,
                        faceValidator: faceValidator,
                        auditService: auditService,
                        onComplete: { result in
                            latestResult = result
                            path = [.result]
                        },
                        onRetry: {
                            path = [.capture]
                        }
                    )
                case .result:
                    ResultView(
                        result: latestResult ?? .fixture,
                        onRestart: {
                            latestResult = nil
                            path = []
                        }
                    )
                case .settings:
                    SettingsView(
                        backendStatus: backendStatus,
                        onRefreshBackend: {
                            Task {
                                await refreshBackend()
                            }
                        }
                    )
                }
            }
        }
        .tint(AuraTheme.ink)
        .preferredColorScheme(.dark)
        .task {
            await refreshBackend()
        }
    }

    @MainActor
    private func refreshBackend() async {
        backendStatus = .checking
        let snapshot = await modeProvider.load()
        auditModes = snapshot.modes
        backendStatus = snapshot.status
    }
}
