import Foundation

enum AuraPhotoSource: String, Codable, CaseIterable {
    case photoLibrary
    case cameraPlaceholder

    var displayName: String {
        switch self {
        case .photoLibrary:
            "Photo library"
        case .cameraPlaceholder:
            "Camera placeholder"
        }
    }
}

struct AuraPhoto: Equatable, Hashable {
    let data: Data?
    let source: AuraPhotoSource
}
