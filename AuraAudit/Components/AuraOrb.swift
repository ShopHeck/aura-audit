import SwiftUI

struct AuraOrb: View {
    var colors: [Color] = [AuraTheme.coral, AuraTheme.violet, AuraTheme.aqua]
    var size: CGFloat = 220
    var isActive = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion || !isActive)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let rotation = isActive && !reduceMotion ? time.truncatingRemainder(dividingBy: 12) / 12 * 360 : 18
            let pulse = isActive && !reduceMotion ? 1 + sin(time * 1.35) * 0.035 : 1

            ZStack {
                Circle()
                    .fill(colors[safe: 1, default: AuraTheme.violet].opacity(0.28))
                    .frame(width: size * 1.28, height: size * 1.28)
                    .blur(radius: size * 0.17)

                Circle()
                    .stroke(
                        AngularGradient(
                            colors: normalizedColors + [normalizedColors[0]],
                            center: .center
                        ),
                        lineWidth: max(2, size * 0.018)
                    )
                    .frame(width: size * 1.10, height: size * 1.10)
                    .opacity(0.72)
                    .rotationEffect(.degrees(-rotation * 0.62))

                Circle()
                    .fill(
                        AngularGradient(
                            colors: normalizedColors + [normalizedColors[0]],
                            center: .center,
                            angle: .degrees(rotation)
                        )
                    )
                    .overlay {
                        RadialGradient(
                            colors: [.white.opacity(0.62), .clear, AuraTheme.canvas.opacity(0.28)],
                            center: UnitPoint(x: 0.38, y: 0.30),
                            startRadius: 0,
                            endRadius: size * 0.64
                        )
                        .clipShape(Circle())
                    }
                    .frame(width: size, height: size)
                    .shadow(color: normalizedColors[0].opacity(0.38), radius: size * 0.16)
                    .scaleEffect(pulse)

                Circle()
                    .stroke(.white.opacity(0.56), lineWidth: max(1, size * 0.008))
                    .frame(width: size * 0.68, height: size * 0.68)

                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.22, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size * 1.34, height: size * 1.34)
        .accessibilityHidden(true)
    }

    private var normalizedColors: [Color] {
        guard colors.count >= 3 else {
            return [AuraTheme.coral, AuraTheme.violet, AuraTheme.aqua]
        }
        return Array(colors.prefix(3))
    }
}

private extension Array where Element == Color {
    subscript(safe index: Int, default fallback: Color) -> Color {
        indices.contains(index) ? self[index] : fallback
    }
}
