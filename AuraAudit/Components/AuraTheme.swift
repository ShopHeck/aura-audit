import SwiftUI

enum AuraTheme {
    static let canvas = Color(red: 0.035, green: 0.035, blue: 0.065)
    static let surface = Color(red: 0.075, green: 0.068, blue: 0.115)
    static let elevatedSurface = Color(red: 0.105, green: 0.095, blue: 0.155)
    static let ink = Color.white
    static let mutedInk = Color(red: 0.76, green: 0.74, blue: 0.82)
    static let coral = Color(red: 1.00, green: 0.37, blue: 0.24)
    static let violet = Color(red: 0.57, green: 0.34, blue: 1.00)
    static let aqua = Color(red: 0.16, green: 0.88, blue: 0.76)
    static let sunshine = Color(red: 1.00, green: 0.78, blue: 0.28)
    static let danger = Color(red: 1.00, green: 0.40, blue: 0.42)

    static let cornerRadius: CGFloat = 22
    static let compactRadius: CGFloat = 15
    static let pagePadding: CGFloat = 22
}

extension View {
    func auraPageTitle() -> some View {
        font(.system(.largeTitle, design: .rounded, weight: .black))
            .tracking(-0.7)
            .foregroundStyle(AuraTheme.ink)
    }

    func auraBodyCopy() -> some View {
        font(.body.weight(.medium))
            .foregroundStyle(AuraTheme.mutedInk)
            .lineSpacing(3)
    }
}
