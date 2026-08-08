import SwiftUI

struct HomeView: View {
    let modes: [AuditMode]
    let backendStatus: BackendConnectionStatus
    let onStart: () -> Void
    let onSettings: () -> Void

    var body: some View {
        ZStack {
            AuraBackground()

            ScrollView {
                VStack(spacing: 0) {
                    topBar

                    VStack(spacing: 18) {
                        AuraOrb(size: 186, isActive: true)
                            .padding(.top, 10)

                        Text("What’s your energy today?")
                            .font(.system(size: 39, weight: .black, design: .rounded))
                            .tracking(-1.2)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(AuraTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Turn one selfie into a playful aura read and a card made for the group chat.")
                            .font(.title3.weight(.medium))
                            .foregroundStyle(AuraTheme.mutedInk)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 10)

                    Button(action: onStart) {
                        HStack(spacing: 10) {
                            Text("Scan my aura")
                            Image(systemName: "arrow.right")
                        }
                    }
                    .buttonStyle(AuraButtonStyle())
                    .padding(.top, 28)
                    .accessibilityIdentifier("startAuditButton")

                    HStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(AuraTheme.aqua)
                        Text("Your selfie stays private and is never shared on the card.")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AuraTheme.mutedInk)
                    }
                    .padding(.vertical, 18)

                    readingsSection
                        .padding(.top, 10)

                    Text("For entertainment only. No beauty scores, identity claims, or appearance judgments.")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk.opacity(0.84))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                        .padding(.top, 20)
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, AuraTheme.pagePadding)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 9) {
                ZStack {
                    Circle()
                        .fill(AuraTheme.coral)
                        .frame(width: 34, height: 34)
                    Image(systemName: "sparkles")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }

                Text("Aura Audit")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuraTheme.ink)
            }

            Spacer()

            Button(action: onSettings) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(AuraTheme.ink)
                    .frame(width: 44, height: 44)
                    .background(AuraTheme.surface)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.10), lineWidth: 1))
            }
            .accessibilityLabel("Settings")
        }
        .padding(.top, 14)
        .padding(.bottom, 12)
    }

    private var readingsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Aura readings")
                    .font(.title2.weight(.black))
                    .foregroundStyle(AuraTheme.ink)

                Spacer()

                Text(statusLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(statusColor)
            }
            .padding(.bottom, 8)

            ForEach(Array(modes.enumerated()), id: \.element.id) { index, mode in
                ModeRow(mode: mode, isCurrent: index == 0)

                if index < modes.count - 1 {
                    Divider()
                        .overlay(.white.opacity(0.10))
                        .padding(.leading, 56)
                }
            }
        }
        .padding(18)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(.white.opacity(0.09), lineWidth: 1)
        }
    }

    private var statusLabel: String {
        backendStatus.kind == .connected ? "LIVE" : "DEMO"
    }

    private var statusColor: Color {
        backendStatus.kind == .connected ? AuraTheme.aqua : AuraTheme.sunshine
    }
}

private struct ModeRow: View {
    let mode: AuditMode
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(iconColor.opacity(0.16))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(iconColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(mode.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                Text(mode.description)
                    .font(.caption)
                    .foregroundStyle(AuraTheme.mutedInk)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            if isCurrent {
                Text("READY")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AuraTheme.aqua)
            } else if mode.isPremium {
                Image(systemName: "lock.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .accessibilityLabel("Premium")
            }
        }
        .padding(.vertical, 11)
    }

    private var icon: String {
        switch mode.id {
        case "group_chat": "bubble.left.and.bubble.right.fill"
        case "main_character": "movieclapper.fill"
        default: "sparkles"
        }
    }

    private var iconColor: Color {
        switch mode.id {
        case "group_chat": AuraTheme.aqua
        case "main_character": AuraTheme.sunshine
        default: AuraTheme.coral
        }
    }
}

#Preview {
    NavigationStack {
        HomeView(
            modes: AuditMode.localFallbacks,
            backendStatus: .mockFallback,
            onStart: {},
            onSettings: {}
        )
    }
}
