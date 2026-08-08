import Foundation

struct AuditMode: Codable, Equatable, Identifiable, Hashable {
    let id: String
    let name: String
    let isPremium: Bool
    let description: String
    let isAvailable: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case isPremium = "premium"
        case description
        case isAvailable = "available"
    }

    init(
        id: String,
        name: String,
        isPremium: Bool,
        description: String,
        isAvailable: Bool = true
    ) {
        self.id = id
        self.name = name
        self.isPremium = isPremium
        self.description = description
        self.isAvailable = isAvailable
    }

    static let localFallbacks = [
        AuditMode(
            id: "classic",
            name: "Classic Aura Audit",
            isPremium: false,
            description: "A fictional vibe read with safe, shareable comedy."
        ),
        AuditMode(
            id: "group_chat",
            name: "Group Chat Energy",
            isPremium: true,
            description: "A playful read on how your aura enters the conversation."
        ),
        AuditMode(
            id: "main_character",
            name: "Main Character Mode",
            isPremium: true,
            description: "A cinematic fictional read with no appearance scoring."
        )
    ]
}
