import SwiftUI

struct SettingsView: View {
    let backendStatus: BackendConnectionStatus
    let journeyEntryCount: Int
    let onRefreshBackend: () -> Void
    let onClearJourney: () -> Void

    @State private var isShowingClearConfirmation = false

    private let privacyURL = URL(string: "https://example.com/aura-audit/privacy")!
    private let supportURL = URL(string: "https://example.com/aura-audit/support")!

    var body: some View {
        ZStack {
            AuraBackground(colors: [AuraTheme.violet, AuraTheme.aqua, AuraTheme.coral])

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Settings")
                            .auraPageTitle()
                        Text("Privacy, connection details, and support.")
                            .auraBodyCopy()
                    }

                    settingsSection("Privacy") {
                        SettingsRow(
                            icon: "photo.badge.checkmark",
                            color: AuraTheme.aqua,
                            title: "Selfie handling",
                            detail: "Raw selfies aren’t stored by default."
                        )

                        SettingsRow(
                            icon: "book.closed.fill",
                            color: AuraTheme.violet,
                            title: "Aura Journey",
                            detail: journeyEntryCount == 1
                                ? "1 generated moment stored privately on this device"
                                : "\(journeyEntryCount) generated moments stored privately on this device"
                        )

                        if journeyEntryCount > 0 {
                            Button(role: .destructive) {
                                isShowingClearConfirmation = true
                            } label: {
                                Label("Clear Aura Journey", systemImage: "trash")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AuraTheme.danger)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 6)
                            }
                        }

                        Link(destination: privacyURL) {
                            SettingsRow(
                                icon: "doc.text.fill",
                                color: AuraTheme.violet,
                                title: "Privacy policy",
                                detail: "Read how Aura Audit handles data",
                                showsChevron: true
                            )
                        }
                    }

                    settingsSection("Aura engine") {
                        SettingsRow(
                            icon: backendIcon,
                            color: backendColor,
                            title: backendTitle,
                            detail: backendStatus.message
                        )

                        if let environment = backendStatus.environment {
                            HStack {
                                Text("Environment")
                                    .foregroundStyle(AuraTheme.mutedInk)
                                Spacer()
                                Text(environment)
                                    .fontWeight(.bold)
                                    .foregroundStyle(AuraTheme.ink)
                            }
                            .font(.subheadline)
                            .padding(.horizontal, 2)
                        }

                        Button(action: onRefreshBackend) {
                            Label("Refresh connection", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(AuraButtonStyle(isProminent: false))
                        .disabled(backendStatus.kind == .checking)
                    }

                    settingsSection("Help") {
                        Link(destination: supportURL) {
                            SettingsRow(
                                icon: "questionmark.bubble.fill",
                                color: AuraTheme.coral,
                                title: "Get support",
                                detail: "Questions, feedback, or a fuzzy signal",
                                showsChevron: true
                            )
                        }

                        HStack {
                            Text("Version")
                                .foregroundStyle(AuraTheme.mutedInk)
                            Spacer()
                            Text("1.0")
                                .fontWeight(.bold)
                                .foregroundStyle(AuraTheme.ink)
                        }
                        .font(.subheadline)
                        .padding(.horizontal, 2)
                    }

                    Text("Aura Audit is fictional entertainment. It does not score attractiveness or make claims about appearance, identity, health, or worth.")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk.opacity(0.84))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 12)
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 30)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Clear your Aura Journey?", isPresented: $isShowingClearConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Clear Journey", role: .destructive, action: onClearJourney)
        } message: {
            Text("This permanently removes every saved aura and completed side quest from this device. Your live AI connection is not affected.")
        }
    }

    private func settingsSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(title)
                .font(.headline.weight(.black))
                .foregroundStyle(AuraTheme.ink)

            VStack(spacing: 14) {
                content()
            }
            .padding(18)
            .background(AuraTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.09), lineWidth: 1)
            }
        }
    }

    private var backendIcon: String {
        switch backendStatus.kind {
        case .connected: "bolt.horizontal.circle.fill"
        case .checking: "arrow.triangle.2.circlepath"
        case .mockFallback: "wand.and.stars"
        case .notChecked: "questionmark.circle.fill"
        case .unavailable: "exclamationmark.triangle.fill"
        }
    }

    private var backendColor: Color {
        switch backendStatus.kind {
        case .connected: AuraTheme.aqua
        case .checking, .notChecked: AuraTheme.sunshine
        case .mockFallback: AuraTheme.violet
        case .unavailable: AuraTheme.danger
        }
    }

    private var backendTitle: String {
        switch backendStatus.kind {
        case .connected: "Live aura engine"
        case .checking: "Checking connection"
        case .mockFallback: "Demo aura engine"
        case .notChecked: "Connection not checked"
        case .unavailable: "Demo fallback active"
        }
    }
}

private struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String
    var showsChevron = false

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(AuraTheme.mutedInk)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 6)

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .padding(.top, 12)
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView(
            backendStatus: .mockFallback,
            journeyEntryCount: 3,
            onRefreshBackend: {},
            onClearJourney: {}
        )
    }
}
