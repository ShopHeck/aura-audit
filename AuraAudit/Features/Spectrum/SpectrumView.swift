import SwiftUI

struct SpectrumView: View {
    @ObservedObject var journeyStore: AuraJourneyStore

    var body: some View {
        ZStack {
            AuraBackground(colors: journeyStore.discoveredTones.map(\.color))

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Aura Spectrum")
                        .auraPageTitle()

                    Text("Your palette grows as you reflect.")
                        .auraBodyCopy()
                        .padding(.top, 5)

                    SpectrumInstrumentView(discoveredTones: Set(journeyStore.discoveredTones))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 18)

                    Text(spectrumSummary)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AuraTheme.ink)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)

                    toneList
                        .padding(.top, 24)

                    questCompletion
                        .padding(.top, 18)

                    Text("Colors are collected from your fictional aura results. They are not personality, health, or identity measurements.")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 8)
                        .padding(.top, 24)
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 18)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var spectrumSummary: String {
        let count = journeyStore.discoveredTones.count
        return switch count {
        case 0: "Your first colors are waiting in your next aura."
        case 1: "One color discovered. Your palette never resets."
        default: "\(count) colors discovered. Your palette never resets."
        }
    }

    private var toneList: some View {
        VStack(spacing: 0) {
            ForEach(AuraSpectrumTone.allCases) { tone in
                let isDiscovered = journeyStore.discoveredTones.contains(tone)

                HStack(spacing: 13) {
                    Circle()
                        .fill(isDiscovered ? tone.color : AuraTheme.elevatedSurface)
                        .frame(width: 17, height: 17)
                        .overlay {
                            if !isDiscovered {
                                Circle().stroke(.white.opacity(0.18), lineWidth: 1)
                            }
                        }
                        .shadow(color: isDiscovered ? tone.color.opacity(0.42) : .clear, radius: 6)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(isDiscovered ? tone.name : "Undiscovered")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(isDiscovered ? AuraTheme.ink : AuraTheme.mutedInk)
                        Text(isDiscovered ? tone.meaning : "A future reflection may reveal this tone.")
                            .font(.caption)
                            .foregroundStyle(AuraTheme.mutedInk)
                    }

                    Spacer()

                    Image(systemName: isDiscovered ? "checkmark" : "circle.dashed")
                        .font(.caption.weight(.black))
                        .foregroundStyle(isDiscovered ? tone.color : AuraTheme.mutedInk.opacity(0.55))
                }
                .padding(.vertical, 13)

                if tone != AuraSpectrumTone.allCases.last {
                    Divider()
                        .overlay(.white.opacity(0.09))
                        .padding(.leading, 30)
                }
            }
        }
        .padding(.horizontal, 17)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(.white.opacity(0.09), lineWidth: 1)
        }
    }

    @ViewBuilder
    private var questCompletion: some View {
        if journeyStore.entries.contains(where: \.isQuestCompleted) {
            HStack(spacing: 16) {
                Image(systemName: "checkmark")
                    .font(.system(size: 23, weight: .black))
                    .foregroundStyle(AuraTheme.sunshine)
                    .frame(width: 58, height: 58)
                    .background(AuraTheme.sunshine.opacity(0.12))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(AuraTheme.sunshine, lineWidth: 3))
                    .shadow(color: AuraTheme.sunshine.opacity(0.28), radius: 10)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Quest complete")
                        .font(.title3.weight(.black))
                        .foregroundStyle(AuraTheme.ink)
                    Text("A small action, fully yours.")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AuraTheme.mutedInk)
                }

                Spacer(minLength: 0)
            }
            .padding(18)
            .background(AuraTheme.sunshine.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(AuraTheme.sunshine.opacity(0.48), lineWidth: 1)
            }
        } else {
            HStack(spacing: 13) {
                Image(systemName: "circle")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AuraTheme.sunshine)
                Text("Complete a side quest to reveal Sunshine Trace.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuraTheme.mutedInk)
            }
            .padding(.horizontal, 4)
        }
    }
}

private struct SpectrumInstrumentView: View {
    let discoveredTones: Set<AuraSpectrumTone>
    private let size: CGFloat = 252

    var body: some View {
        ZStack {
            ForEach(Array(AuraSpectrumTone.allCases.enumerated()), id: \.element.id) { index, tone in
                let count = Double(AuraSpectrumTone.allCases.count)
                let gap = 0.012
                let start = Double(index) / count + gap
                let end = Double(index + 1) / count - gap
                let discovered = discoveredTones.contains(tone)

                Circle()
                    .trim(from: start, to: end)
                    .stroke(
                        discovered ? tone.color : AuraTheme.elevatedSurface,
                        style: StrokeStyle(lineWidth: discovered ? 8 : 5, lineCap: .round)
                    )
                    .frame(width: size * 0.84, height: size * 0.84)
                    .rotationEffect(.degrees(-90))

                Circle()
                    .fill(discovered ? tone.color : AuraTheme.canvas)
                    .frame(width: 16, height: 16)
                    .overlay(Circle().stroke(discovered ? tone.color : AuraTheme.mutedInk, lineWidth: 2))
                    .shadow(color: discovered ? tone.color.opacity(0.50) : .clear, radius: 6)
                    .offset(y: -size * 0.42)
                    .rotationEffect(.degrees(Double(index) / count * 360))
            }

            Circle()
                .stroke(.white.opacity(0.10), style: StrokeStyle(lineWidth: 1, dash: [4, 5]))
                .frame(width: size * 0.60, height: size * 0.60)

            AuraOrb(
                colors: discoveredTones.prefix(3).map(\.color),
                size: size * 0.35,
                isActive: true
            )
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Aura spectrum")
        .accessibilityValue("\(discoveredTones.count) of \(AuraSpectrumTone.allCases.count) colors discovered")
    }
}

#Preview {
    NavigationStack {
        SpectrumView(journeyStore: AuraJourneyStore())
    }
}
