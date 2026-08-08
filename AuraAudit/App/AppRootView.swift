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
    @State private var selectedTab: AuraTab
    @StateObject private var journeyStore: AuraJourneyStore

    init(
        faceValidator: any FaceValidationServicing = MockFaceValidationService(),
        auditService: (any AuraAuditGenerating)? = nil,
        backendClient: any AuraBackendServicing = CloudflareAuraBackendClient(),
        journeyStore: AuraJourneyStore? = nil
    ) {
        self.faceValidator = faceValidator
        self.auditService = auditService ?? FallbackAuraAuditService(
            primary: BackendAuraAuditService(client: backendClient),
            fallback: MockAuraAuditService()
        )
        self.modeProvider = BackendModeProvider(client: backendClient)
        _selectedTab = State(initialValue: Self.requestedInitialTab)
        _journeyStore = StateObject(wrappedValue: journeyStore ?? AuraJourneyStore())
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack(path: $path) {
                HomeView(
                    modes: auditModes,
                    backendStatus: backendStatus,
                    journeyStore: journeyStore,
                    onStart: { path.append(.consent) },
                    onSettings: { path.append(.settings) }
                )
                .navigationDestination(for: AuraRoute.self) { route in
                    journeyDestination(for: route)
                }
            }
            .tabItem {
                Label("Journey", systemImage: "circle.hexagongrid")
            }
            .tag(AuraTab.journey)

            NavigationStack {
                JournalView(journeyStore: journeyStore)
            }
            .tabItem {
                Label("Journal", systemImage: "book.closed")
            }
            .tag(AuraTab.journal)

            NavigationStack {
                SpectrumView(journeyStore: journeyStore)
            }
            .tabItem {
                Label("Spectrum", systemImage: "circle.dotted")
            }
            .tag(AuraTab.spectrum)
        }
        .tint(selectedTab.tint)
        .toolbarBackground(AuraTheme.canvas, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .preferredColorScheme(.dark)
        .task {
            await refreshBackend()
        }
    }

    @ViewBuilder
    private func journeyDestination(for route: AuraRoute) -> some View {
        switch route {
        case .consent:
            ConsentView {
                path.append(.capture)
            }
            .toolbar(.hidden, for: .tabBar)
        case .capture:
            PhotoCaptureView { photo in
                path.append(.loading(photo))
            }
            .toolbar(.hidden, for: .tabBar)
        case .loading(let photo):
            LoadingView(
                photo: photo,
                faceValidator: faceValidator,
                auditService: auditService,
                onComplete: { result in
                    latestResult = result
                    journeyStore.add(result)
                    path = [.result]
                },
                onRetry: {
                    path = [.capture]
                }
            )
            .toolbar(.hidden, for: .tabBar)
        case .result:
            ResultView(
                result: latestResult ?? .fixture,
                isQuestCompleted: journeyStore.isQuestCompleted(for: (latestResult ?? .fixture).id),
                onQuestComplete: {
                    journeyStore.completeQuest(for: (latestResult ?? .fixture).id)
                },
                onRestart: {
                    latestResult = nil
                    path = []
                }
            )
            .toolbar(.hidden, for: .tabBar)
        case .settings:
            SettingsView(
                backendStatus: backendStatus,
                journeyEntryCount: journeyStore.entries.count,
                onRefreshBackend: {
                    Task {
                        await refreshBackend()
                    }
                },
                onClearJourney: journeyStore.clearJourney
            )
            .toolbar(.hidden, for: .tabBar)
        }
    }

    @MainActor
    private func refreshBackend() async {
        backendStatus = .checking
        let snapshot = await modeProvider.load()
        auditModes = snapshot.modes
        backendStatus = snapshot.status
    }

    private static var requestedInitialTab: AuraTab {
#if DEBUG
        guard let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--aura-tab=") }) else {
            return .journey
        }

        switch argument.replacingOccurrences(of: "--aura-tab=", with: "") {
        case "journal": return .journal
        case "spectrum": return .spectrum
        default: return .journey
        }
#else
        return .journey
#endif
    }
}

private enum AuraTab: Hashable {
    case journey
    case journal
    case spectrum

    var tint: Color {
        switch self {
        case .journey: AuraTheme.coral
        case .journal: AuraTheme.violet
        case .spectrum: AuraTheme.sunshine
        }
    }
}
