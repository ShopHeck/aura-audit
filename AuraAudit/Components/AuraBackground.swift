import SwiftUI

struct AuraBackground: View {
    var colors: [Color] = [AuraTheme.violet, AuraTheme.coral, AuraTheme.aqua]

    var body: some View {
        ZStack {
            AuraTheme.canvas

            Circle()
                .fill(colors[safe: 0, default: AuraTheme.violet].opacity(0.28))
                .frame(width: 380, height: 380)
                .blur(radius: 100)
                .offset(x: 150, y: -310)

            Circle()
                .fill(colors[safe: 1, default: AuraTheme.coral].opacity(0.20))
                .frame(width: 330, height: 330)
                .blur(radius: 110)
                .offset(x: -170, y: 260)

            LinearGradient(
                colors: [.clear, AuraTheme.canvas.opacity(0.86)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}

private extension Array where Element == Color {
    subscript(safe index: Int, default fallback: Color) -> Color {
        indices.contains(index) ? self[index] : fallback
    }
}
