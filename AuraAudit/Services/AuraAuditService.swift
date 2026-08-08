import Foundation

protocol AuraAuditGenerating {
    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult
}

protocol InstallIdentifierProviding {
    var installId: String { get }
}

struct UserDefaultsInstallIdentifierProvider: InstallIdentifierProviding {
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = "auraAudit.installId") {
        self.defaults = defaults
        self.key = key
    }

    var installId: String {
        if let existing = defaults.string(forKey: key), !existing.isEmpty {
            return existing
        }

        let created = UUID().uuidString
        defaults.set(created, forKey: key)
        return created
    }
}

struct BackendAuraAuditService: AuraAuditGenerating {
    private let client: any AuraBackendServicing
    private let installIdentifierProvider: any InstallIdentifierProviding
    private let mode: String

    init(
        client: any AuraBackendServicing,
        installIdentifierProvider: any InstallIdentifierProviding = UserDefaultsInstallIdentifierProvider(),
        mode: String = "classic"
    ) {
        self.client = client
        self.installIdentifierProvider = installIdentifierProvider
        self.mode = mode
    }

    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult {
        guard let data = photo.data, !data.isEmpty else {
            throw BackendClientError.notConfigured
        }

        let request = BackendAuditRequest(
            installId: installIdentifierProvider.installId,
            mode: mode,
            imageData: data
        )
        return try await client.createAudit(request)
    }
}

struct FallbackAuraAuditService: AuraAuditGenerating {
    private let primary: any AuraAuditGenerating
    private let fallback: any AuraAuditGenerating

    init(primary: any AuraAuditGenerating, fallback: any AuraAuditGenerating) {
        self.primary = primary
        self.fallback = fallback
    }

    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult {
        do {
            return try await primary.generateResult(for: photo)
        } catch {
            return try await fallback.generateResult(for: photo)
        }
    }
}

struct MockAuraAuditService: AuraAuditGenerating {
    private let fixtures: [AuraAuditResult] = [
        .fixture,
        AuraAuditResult(
            id: UUID(uuidString: "A78F1000-1111-4444-9000-000000000002") ?? UUID(),
            title: "Friendly Plot Twist Aura",
            subtitle: "A harmless fictional read with excellent timing and a tiny flair for surprise.",
            palette: [
                AuraPaletteColor(red: 0.07, green: 0.47, blue: 0.36),
                AuraPaletteColor(red: 0.93, green: 0.31, blue: 0.45),
                AuraPaletteColor(red: 0.98, green: 0.84, blue: 0.32)
            ],
            signals: [
                "Turns awkward pauses into bonus scenes.",
                "Can make a sidewalk feel like a premiere.",
                "Carries just enough mystery to keep brunch interesting."
            ],
            dailyQuest: "Make a small plan and give it a dramatic title.",
            sharePrompt: "Your aura card is the punchline."
        ),
        AuraAuditResult(
            id: UUID(uuidString: "A78F1000-1111-4444-9000-000000000003") ?? UUID(),
            title: "Soft Launch Legend",
            subtitle: "A mock personality postcard for someone entering the chat at exactly the right volume.",
            palette: [
                AuraPaletteColor(red: 0.49, green: 0.23, blue: 0.78),
                AuraPaletteColor(red: 0.18, green: 0.67, blue: 0.92),
                AuraPaletteColor(red: 0.98, green: 0.46, blue: 0.30)
            ],
            signals: [
                "Makes errands feel curated.",
                "Knows when to commit to the bit.",
                "Radiates useful side-character wisdom."
            ],
            dailyQuest: "Rename one boring task like it belongs in a movie trailer.",
            sharePrompt: "Share the vibe, keep the photo private."
        )
    ]

    func generateResult(for photo: AuraPhoto) async throws -> AuraAuditResult {
        try await Task.sleep(nanoseconds: 650_000_000)

        if photo.source == .cameraPlaceholder {
            return fixtures[1]
        }

        let count = photo.data?.count ?? 0
        return fixtures[count % fixtures.count]
    }
}
