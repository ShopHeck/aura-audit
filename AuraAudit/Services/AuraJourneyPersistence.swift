import Foundation

protocol AuraJourneyPersisting {
    func load() throws -> AuraJourneyArchive?
    func save(_ archive: AuraJourneyArchive) throws
}

struct UserDefaultsAuraJourneyPersistence: AuraJourneyPersisting {
    private let defaults: UserDefaults
    private let key: String

    init(
        defaults: UserDefaults = .standard,
        key: String = "auraJourney.archive.v1"
    ) {
        self.defaults = defaults
        self.key = key
    }

    func load() throws -> AuraJourneyArchive? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try Self.decoder.decode(AuraJourneyArchive.self, from: data)
    }

    func save(_ archive: AuraJourneyArchive) throws {
        defaults.set(try Self.encoder.encode(archive), forKey: key)
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
