import SwiftUI

struct ConsentView: View {
    let onContinue: () -> Void

    @State private var acceptsEntertainment = false
    @State private var acceptsPhotoHandling = false
    @State private var acceptsKindnessRules = false

    private var canContinue: Bool {
        acceptsEntertainment && acceptsPhotoHandling && acceptsKindnessRules
    }

    var body: some View {
        ZStack {
            AuraBackground(colors: [AuraTheme.aqua, AuraTheme.violet, AuraTheme.coral])

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    VStack(spacing: 12) {
                        ConsentToggle(
                            icon: "theatermasks.fill",
                            title: "Just for fun",
                            detail: "This is a fictional reading, not an assessment.",
                            isOn: $acceptsEntertainment
                        )
                        ConsentToggle(
                            icon: "photo.badge.checkmark",
                            title: "My photo stays private",
                            detail: "The selfie is used for this scan and never appears on the share card.",
                            isOn: $acceptsPhotoHandling
                        )
                        ConsentToggle(
                            icon: "heart.fill",
                            title: "Keep it kind",
                            detail: "No beauty scores, body insults, or claims about identity or worth.",
                            isOn: $acceptsKindnessRules
                        )
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .font(.title3)
                            .foregroundStyle(AuraTheme.aqua)
                        Text("Aura Audit is designed to create a joke worth sharing—not a judgment about you.")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AuraTheme.mutedInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 4)

                    Button(action: onContinue) {
                        HStack {
                            Text(canContinue ? "Choose a selfie" : "Confirm all three")
                            Image(systemName: canContinue ? "arrow.right" : "checkmark.circle")
                        }
                    }
                    .buttonStyle(AuraButtonStyle())
                    .disabled(!canContinue)
                    .opacity(canContinue ? 1 : 0.46)
                    .accessibilityIdentifier("consentContinueButton")
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 30)
                .padding(.bottom, 36)
            }
        }
        .navigationTitle("Your privacy")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AuraTheme.aqua.opacity(0.14))
                    .frame(width: 58, height: 58)
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(AuraTheme.aqua)
            }

            Text("Three promises before we scan")
                .auraPageTitle()

            Text("A clear agreement keeps the experience private, playful, and human.")
                .auraBodyCopy()
        }
    }
}

private struct ConsentToggle: View {
    let icon: String
    let title: String
    let detail: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(alignment: .top, spacing: 13) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(isOn ? AuraTheme.aqua : AuraTheme.mutedInk)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.bold))
                        .foregroundStyle(AuraTheme.ink)
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(AuraTheme.mutedInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .tint(AuraTheme.aqua)
        .padding(17)
        .background(isOn ? AuraTheme.aqua.opacity(0.09) : AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(isOn ? AuraTheme.aqua.opacity(0.46) : .white.opacity(0.08), lineWidth: 1)
        }
        .animation(.easeOut(duration: 0.18), value: isOn)
    }
}

#Preview {
    NavigationStack {
        ConsentView(onContinue: {})
    }
}
