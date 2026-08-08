import Foundation

enum FaceValidationStatus: Equatable {
    case valid
    case noFaceDetected
    case tooManyFaces
    case lowConfidence

    var message: String {
        switch self {
        case .valid:
            "Ready for a fictional audit."
        case .noFaceDetected:
            "We could not find a clear face in this mock pass. Try another photo."
        case .tooManyFaces:
            "This prototype works with one person at a time."
        case .lowConfidence:
            "The mock validator wants a clearer, brighter photo."
        }
    }
}

struct FaceValidationResult: Equatable {
    let status: FaceValidationStatus
    let guidance: String

    var isValid: Bool {
        status == .valid
    }
}

protocol FaceValidationServicing {
    func validate(_ photo: AuraPhoto) async throws -> FaceValidationResult
}

struct MockFaceValidationService: FaceValidationServicing {
    func validate(_ photo: AuraPhoto) async throws -> FaceValidationResult {
        if photo.source == .cameraPlaceholder {
            return FaceValidationResult(status: .valid, guidance: FaceValidationStatus.valid.message)
        }

        guard let data = photo.data, !data.isEmpty else {
            return FaceValidationResult(status: .noFaceDetected, guidance: FaceValidationStatus.noFaceDetected.message)
        }

        if data.count < 256 {
            return FaceValidationResult(status: .lowConfidence, guidance: FaceValidationStatus.lowConfidence.message)
        }

        return FaceValidationResult(status: .valid, guidance: FaceValidationStatus.valid.message)
    }
}
