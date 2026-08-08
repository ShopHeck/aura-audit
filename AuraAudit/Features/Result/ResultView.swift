import SwiftUI
import UIKit

struct ResultView: View {
    let result: AuraAuditResult
    let isQuestCompleted: Bool
    let onQuestComplete: (() -> Void)?
    let onRestart: (() -> Void)?

    @State private var shareCard: ShareCardItem?

    init(
        result: AuraAuditResult,
        isQuestCompleted: Bool = false,
        onQuestComplete: (() -> Void)? = nil,
        onRestart: (() -> Void)?
    ) {
        self.result = result
        self.isQuestCompleted = isQuestCompleted
        self.onQuestComplete = onQuestComplete
        self.onRestart = onRestart
    }

    private var auraColors: [Color] {
        result.palette.map(\.color)
    }

    var body: some View {
        ZStack {
            AuraBackground(colors: auraColors)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    reveal
                    signalSection
                    questSection

                    VStack(spacing: 12) {
                        Button {
                            shareCard = ShareCardItem(image: ShareCardRenderer().render(result: result))
                        } label: {
                            Label("Share my aura", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(AuraButtonStyle())
                        .accessibilityIdentifier("createShareCardButton")

                        if let onRestart {
                            Button(action: onRestart) {
                                Label("Scan another photo", systemImage: "arrow.counterclockwise")
                            }
                            .buttonStyle(AuraButtonStyle(isProminent: false))
                        }
                    }

                    Text(result.disclaimer)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk.opacity(0.84))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 22)
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 18)
            }
        }
        .navigationTitle("Your reading")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $shareCard) { item in
            ShareSheet(items: [item.image])
        }
    }

    private var reveal: some View {
        VStack(spacing: 16) {
            Text("Your aura came back as…")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AuraTheme.aqua)

            AuraOrb(colors: auraColors, size: 198, isActive: true)

            Text(result.title)
                .font(.system(size: 38, weight: .black, design: .rounded))
                .tracking(-1)
                .multilineTextAlignment(.center)
                .foregroundStyle(AuraTheme.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(result.subtitle)
                .font(.title3.weight(.medium))
                .foregroundStyle(AuraTheme.mutedInk)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            paletteStrip
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
    }

    private var paletteStrip: some View {
        HStack(spacing: 8) {
            ForEach(Array(result.palette.enumerated()), id: \.offset) { index, color in
                HStack(spacing: 7) {
                    Circle()
                        .fill(color.color)
                        .frame(width: 12, height: 12)
                    Text(["Core", "Spark", "Edge"][min(index, 2)])
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuraTheme.mutedInk)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 8)
                .background(AuraTheme.surface)
                .clipShape(Capsule())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Aura palette with core, spark, and edge colors")
    }

    private var signalSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Your signals")
                    .font(.title2.weight(.black))
                    .foregroundStyle(AuraTheme.ink)
                Spacer()
                Image(systemName: "waveform.path.ecg")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuraTheme.coral)
            }
            .padding(.bottom, 10)

            ForEach(Array(result.signals.enumerated()), id: \.offset) { index, signal in
                HStack(alignment: .top, spacing: 13) {
                    ZStack {
                        Circle()
                            .fill(auraColors[safe: index, default: AuraTheme.violet].opacity(0.16))
                            .frame(width: 32, height: 32)
                        Image(systemName: "sparkle")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(auraColors[safe: index, default: AuraTheme.violet])
                    }

                    Text(signal)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AuraTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 13)

                if index < result.signals.count - 1 {
                    Divider()
                        .overlay(.white.opacity(0.09))
                        .padding(.leading, 45)
                }
            }
        }
        .padding(19)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(.white.opacity(0.09), lineWidth: 1)
        }
    }

    private var questSection: some View {
        Button {
            guard !isQuestCompleted else { return }
            onQuestComplete?()
        } label: {
            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 10) {
                    Image(systemName: isQuestCompleted ? "checkmark" : "flag.checkered")
                        .font(.headline.weight(.black))
                        .frame(width: 34, height: 34)
                        .background(AuraTheme.sunshine.opacity(isQuestCompleted ? 0.16 : 0.08))
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(AuraTheme.sunshine.opacity(isQuestCompleted ? 0.92 : 0.28), lineWidth: 2)
                        }
                        .symbolEffect(.bounce, value: isQuestCompleted)

                    Text(isQuestCompleted ? "Quest complete" : "Today’s side quest")
                        .font(.headline.weight(.black))

                    Spacer()

                    if !isQuestCompleted {
                        Text("MARK DONE")
                            .font(.caption2.weight(.black))
                    }
                }
                .foregroundStyle(AuraTheme.sunshine)

                Text(result.dailyQuest)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(isQuestCompleted ? "A small action, fully yours." : result.sharePrompt)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .multilineTextAlignment(.leading)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AuraTheme.sunshine.opacity(isQuestCompleted ? 0.12 : 0.08))
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(AuraTheme.sunshine.opacity(isQuestCompleted ? 0.56 : 0.30), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: isQuestCompleted)
        .accessibilityHint(isQuestCompleted ? "Completed" : "Marks this side quest complete")
    }
}

struct ShareCardItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

private extension Array where Element == Color {
    subscript(safe index: Int, default fallback: Color) -> Color {
        indices.contains(index) ? self[index] : fallback
    }
}

#Preview {
    NavigationStack {
        ResultView(result: .fixture, onQuestComplete: {}, onRestart: {})
    }
}
