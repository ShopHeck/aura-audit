import SwiftUI

struct AuraButtonStyle: ButtonStyle {
    let isProminent: Bool

    init(isProminent: Bool = true) {
        self.isProminent = isProminent
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .foregroundStyle(isProminent ? Color.white : AuraTheme.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(background(configuration: configuration))
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous))
            .overlay {
                if !isProminent {
                    RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous)
                        .stroke(.white.opacity(0.16), lineWidth: 1)
                }
            }
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }

    private func background(configuration: Configuration) -> some ShapeStyle {
        if isProminent {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [
                        AuraTheme.coral.opacity(configuration.isPressed ? 0.78 : 1),
                        Color(red: 0.92, green: 0.25, blue: 0.42).opacity(configuration.isPressed ? 0.78 : 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }

        return AnyShapeStyle(AuraTheme.elevatedSurface.opacity(configuration.isPressed ? 0.86 : 1))
    }
}
