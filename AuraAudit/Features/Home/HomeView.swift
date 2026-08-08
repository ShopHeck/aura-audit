import SwiftUI

struct HomeView: View {
    let modes: [AuditMode]
    let backendStatus: BackendConnectionStatus
    @ObservedObject var journeyStore: AuraJourneyStore
    let onStart: () -> Void
    let onSettings: () -> Void

    var body: some View {
        ZStack {
            AuraBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar

                    Text(greeting)
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .tracking(-1)
                        .foregroundStyle(AuraTheme.ink)
                        .padding(.top, 10)

                    Text("A moment for you, whenever you’re ready.")
                        .font(.body.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk)
                        .padding(.top, 5)

                    JourneyConstellationView(days: journeyStore.journeyDays)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)

                    Text(journeyStore.weeklyMomentumText)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AuraTheme.ink)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.top, -8)

                    latestAura
                        .padding(.top, 20)

                    if let latest = journeyStore.latestEntry {
                        sideQuest(for: latest)
                            .padding(.top, 12)
                    }

                    readingStatus
                        .padding(.top, 20)

                    if let issue = journeyStore.persistenceIssue {
                        Label(issue, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AuraTheme.sunshine)
                            .padding(.top, 16)
                            .accessibilityLabel("Journey storage notice. \(issue)")
                    }

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(AuraTheme.aqua)
                        Text("Only your aura text and colors are journaled on this device. Your selfie is not saved.")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AuraTheme.mutedInk)
                    }
                    .padding(.top, 18)

                    Text("For entertainment only. No beauty scores, identity claims, or appearance judgments.")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk.opacity(0.84))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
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

                Text("Aura Journey")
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
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var latestAura: some View {
        if let entry = journeyStore.latestEntry {
            VStack(alignment: .leading, spacing: 15) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Latest aura")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuraTheme.mutedInk)
                        Text(entry.result.title)
                            .font(.title2.weight(.black))
                            .foregroundStyle(AuraTheme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 12)

                    paletteStrip(entry.result.palette)
                }

                Button(action: onStart) {
                    Label("Scan today’s aura", systemImage: "sparkles")
                }
                .buttonStyle(AuraButtonStyle())
                .accessibilityIdentifier("startAuditButton")
            }
            .padding(18)
            .background(AuraTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.09), lineWidth: 1)
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your journey is ready")
                    .font(.title2.weight(.black))
                    .foregroundStyle(AuraTheme.ink)

                Text("Your first playful reading becomes a private journal moment. Progress never resets.")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onStart) {
                    Label("Scan today’s aura", systemImage: "sparkles")
                }
                .buttonStyle(AuraButtonStyle())
                .accessibilityIdentifier("startAuditButton")
                .padding(.top, 4)
            }
            .padding(18)
            .background(AuraTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(AuraTheme.violet.opacity(0.30), lineWidth: 1)
            }
        }
    }

    private func sideQuest(for entry: AuraJournalEntry) -> some View {
        Button {
            guard !entry.isQuestCompleted else { return }
            journeyStore.completeQuest(for: entry.id)
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(entry.isQuestCompleted ? "Quest complete" : "Today’s side quest")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(entry.isQuestCompleted ? AuraTheme.sunshine : AuraTheme.mutedInk)

                    Text(entry.result.dailyQuest)
                        .font(.body.weight(.bold))
                        .foregroundStyle(AuraTheme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: entry.isQuestCompleted ? "checkmark" : "circle")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(AuraTheme.sunshine)
                    .frame(width: 42, height: 42)
                    .background(AuraTheme.sunshine.opacity(entry.isQuestCompleted ? 0.14 : 0.04))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(AuraTheme.sunshine, lineWidth: 2))
                    .symbolEffect(.bounce, value: entry.isQuestCompleted)
            }
            .padding(18)
            .background(AuraTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(AuraTheme.sunshine.opacity(entry.isQuestCompleted ? 0.52 : 0.24), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: entry.isQuestCompleted)
        .accessibilityHint(entry.isQuestCompleted ? "Completed" : "Marks this side quest complete")
    }

    private var readingStatus: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(statusColor.opacity(0.14))
                    .frame(width: 44, height: 44)
                Image(systemName: backendStatus.kind == .connected ? "bolt.horizontal.circle.fill" : "sparkles")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(statusColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(modes.first?.name ?? "Classic Aura Audit")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                Text(backendStatus.kind == .connected ? "Live AI reading ready" : "Private demo reading ready")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AuraTheme.mutedInk)
            }

            Spacer()

            Text(backendStatus.kind == .connected ? "LIVE" : "DEMO")
                .font(.caption2.weight(.black))
                .foregroundStyle(statusColor)
        }
        .padding(.horizontal, 4)
    }

    private func paletteStrip(_ palette: [AuraPaletteColor]) -> some View {
        HStack(spacing: 5) {
            ForEach(Array(palette.prefix(3).enumerated()), id: \.offset) { _, paletteColor in
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(paletteColor.color)
                    .frame(width: 27, height: 27)
            }
        }
        .accessibilityHidden(true)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        return switch hour {
        case 5..<12: "Good morning."
        case 12..<17: "Good afternoon."
        default: "Good evening."
        }
    }

    private var statusColor: Color {
        backendStatus.kind == .connected ? AuraTheme.aqua : AuraTheme.sunshine
    }
}

#Preview {
    NavigationStack {
        HomeView(
            modes: AuditMode.localFallbacks,
            backendStatus: .mockFallback,
            journeyStore: AuraJourneyStore(),
            onStart: {},
            onSettings: {}
        )
    }
}
