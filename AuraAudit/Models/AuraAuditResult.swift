import Foundation
import SwiftUI
import UIKit

struct AuraPaletteColor: Codable, Equatable {
    let red: Double
    let green: Double
    let blue: Double

    var color: Color {
        Color(red: red, green: green, blue: blue)
    }

    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}

struct AuraAuditResult: Codable, Equatable, Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let palette: [AuraPaletteColor]
    let signals: [String]
    let dailyQuest: String
    let sharePrompt: String
    let disclaimer: String

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        palette: [AuraPaletteColor],
        signals: [String],
        dailyQuest: String,
        sharePrompt: String,
        disclaimer: String = "Fictional entertainment only. Not a measure of appearance, identity, health, or worth."
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.palette = palette
        self.signals = signals
        self.dailyQuest = dailyQuest
        self.sharePrompt = sharePrompt
        self.disclaimer = disclaimer
    }

    static let fixture = AuraAuditResult(
        id: UUID(uuidString: "A78F1000-1111-4444-9000-000000000001") ?? UUID(),
        title: "Cosmic Side Quest Energy",
        subtitle: "A playful read for someone who always knows where the good snacks are hidden.",
        palette: [
            AuraPaletteColor(red: 0.16, green: 0.28, blue: 0.86),
            AuraPaletteColor(red: 0.00, green: 0.70, blue: 0.64),
            AuraPaletteColor(red: 1.00, green: 0.63, blue: 0.22)
        ],
        signals: [
            "Finds the fun button in normal situations.",
            "Has a suspiciously accurate playlist for errands.",
            "Would be trusted with the group chat lore."
        ],
        dailyQuest: "Text one friend a compliment that sounds like a prophecy.",
        sharePrompt: "Post the card, not the selfie."
    )
}
