import SwiftUI

struct InfoPanel<Content: View>: View {
    var tone: Color = AuraTheme.violet
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(tone.opacity(0.24), lineWidth: 1)
        )
    }
}
