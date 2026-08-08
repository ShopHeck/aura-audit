import Foundation
import SwiftUI

struct AuraJournalEntry: Codable, Equatable, Identifiable {
    let result: AuraAuditResult
    let createdAt: Date
    var questCompletedAt: Date?

    var id: UUID { result.id }
    var isQuestCompleted: Bool { questCompletedAt != nil }
}

struct AuraJourneyArchive: Codable, Equatable {
    let schemaVersion: Int
    var entries: [AuraJournalEntry]

    init(schemaVersion: Int = 1, entries: [AuraJournalEntry] = []) {
        self.schemaVersion = schemaVersion
        self.entries = entries
    }
}

struct AuraJourneyDay: Identifiable, Equatable {
    let date: Date
    let hasMoment: Bool
    let isToday: Bool

    var id: Date { date }
}

enum AuraSpectrumTone: String, CaseIterable, Codable, Identifiable {
    case coralSpark
    case emberGlow
    case sunshineTrace
    case limeLift
    case aquaCalm
    case skyDrift
    case indigoDream
    case violetPulse
    case magentaMuse
    case roseEcho
    case moonSilver
    case midnightInk

    var id: String { rawValue }

    var name: String {
        switch self {
        case .coralSpark: "Coral Spark"
        case .emberGlow: "Ember Glow"
        case .sunshineTrace: "Sunshine Trace"
        case .limeLift: "Lime Lift"
        case .aquaCalm: "Aqua Calm"
        case .skyDrift: "Sky Drift"
        case .indigoDream: "Indigo Dream"
        case .violetPulse: "Violet Pulse"
        case .magentaMuse: "Magenta Muse"
        case .roseEcho: "Rose Echo"
        case .moonSilver: "Moon Silver"
        case .midnightInk: "Midnight Ink"
        }
    }

    var insightName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    var meaning: String {
        switch self {
        case .coralSpark: "warm · alive · expressive"
        case .emberGlow: "bold · grounded · bright"
        case .sunshineTrace: "steady · kind · present"
        case .limeLift: "fresh · playful · curious"
        case .aquaCalm: "open · clear · connected"
        case .skyDrift: "light · spacious · easy"
        case .indigoDream: "deep · thoughtful · fluid"
        case .violetPulse: "sensitive · vivid · intuitive"
        case .magentaMuse: "creative · magnetic · free"
        case .roseEcho: "soft · generous · warm"
        case .moonSilver: "quiet · lucid · balanced"
        case .midnightInk: "still · focused · certain"
        }
    }

    var paletteColor: AuraPaletteColor {
        switch self {
        case .coralSpark: AuraPaletteColor(red: 1.00, green: 0.37, blue: 0.24)
        case .emberGlow: AuraPaletteColor(red: 1.00, green: 0.55, blue: 0.20)
        case .sunshineTrace: AuraPaletteColor(red: 1.00, green: 0.78, blue: 0.28)
        case .limeLift: AuraPaletteColor(red: 0.55, green: 0.86, blue: 0.30)
        case .aquaCalm: AuraPaletteColor(red: 0.16, green: 0.88, blue: 0.76)
        case .skyDrift: AuraPaletteColor(red: 0.28, green: 0.68, blue: 1.00)
        case .indigoDream: AuraPaletteColor(red: 0.27, green: 0.35, blue: 0.92)
        case .violetPulse: AuraPaletteColor(red: 0.57, green: 0.34, blue: 1.00)
        case .magentaMuse: AuraPaletteColor(red: 0.92, green: 0.28, blue: 0.78)
        case .roseEcho: AuraPaletteColor(red: 1.00, green: 0.43, blue: 0.59)
        case .moonSilver: AuraPaletteColor(red: 0.76, green: 0.74, blue: 0.82)
        case .midnightInk: AuraPaletteColor(red: 0.13, green: 0.12, blue: 0.22)
        }
    }

    var color: Color { paletteColor.color }

    static func nearest(to color: AuraPaletteColor) -> AuraSpectrumTone {
        allCases.min { lhs, rhs in
            lhs.distance(to: color) < rhs.distance(to: color)
        } ?? .violetPulse
    }

    private func distance(to color: AuraPaletteColor) -> Double {
        let reference = paletteColor
        let red = reference.red - color.red
        let green = reference.green - color.green
        let blue = reference.blue - color.blue
        return red * red + green * green + blue * blue
    }
}
