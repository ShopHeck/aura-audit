import XCTest
@testable import AuraAudit

@MainActor
final class AuraJourneyStoreTests: XCTestCase {
    func testAddingAResultPersistsItAndIgnoresDuplicateCallbacks() {
        let persistence = InMemoryJourneyPersistence()
        let store = makeStore(persistence: persistence)
        let result = makeResult(id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!)

        store.add(result)
        store.add(result)

        XCTAssertEqual(store.entries.map(\.result), [result])
        XCTAssertEqual(persistence.savedArchives.count, 1)
        XCTAssertNil(store.persistenceIssue)
    }

    func testWeeklyMomentumCountsUniqueDaysInsideTheRollingSevenDayWindow() {
        let persistence = InMemoryJourneyPersistence()
        let store = makeStore(persistence: persistence)

        store.add(makeResult(), createdAt: now.addingTimeInterval(-60 * 60))
        store.add(makeResult(), createdAt: now.addingTimeInterval(-2 * 60 * 60))
        store.add(makeResult(), createdAt: now.addingTimeInterval(-24 * 60 * 60))
        store.add(makeResult(), createdAt: now.addingTimeInterval(-7 * 24 * 60 * 60))

        XCTAssertEqual(store.weeklyMomentCount, 2)
        XCTAssertEqual(store.journeyDays.count, 7)
        XCTAssertEqual(store.journeyDays.filter(\.hasMoment).count, 2)
        XCTAssertEqual(store.weeklyMomentumText, "2 moments this week, at your pace.")
    }

    func testCompletingAQuestIsIdempotentAndRevealsSunshineTrace() {
        let persistence = InMemoryJourneyPersistence()
        let store = makeStore(persistence: persistence)
        let result = makeResult()
        store.add(result)

        store.completeQuest(for: result.id)
        store.completeQuest(for: result.id)

        XCTAssertTrue(store.isQuestCompleted(for: result.id))
        XCTAssertTrue(store.discoveredTones.contains(.sunshineTrace))
        XCTAssertEqual(persistence.savedArchives.count, 2)
    }

    func testRepeatedPaletteToneCreatesAPlainLanguageInsight() {
        let persistence = InMemoryJourneyPersistence()
        let store = makeStore(persistence: persistence)
        let aqua = AuraPaletteColor(red: 0.16, green: 0.88, blue: 0.76)

        store.add(makeResult(palette: [aqua]), createdAt: now)
        store.add(makeResult(palette: [aqua]), createdAt: now.addingTimeInterval(-24 * 60 * 60))

        XCTAssertEqual(store.recentToneInsight, "Aqua appeared in 2 recent moments.")
    }

    func testUserDefaultsPersistenceRoundTripsOnlyTheJournalArchive() throws {
        let suiteName = "AuraJourneyStoreTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let persistence = UserDefaultsAuraJourneyPersistence(defaults: defaults)
        let archive = AuraJourneyArchive(
            entries: [
                AuraJournalEntry(
                    result: makeResult(),
                    createdAt: now,
                    questCompletedAt: now.addingTimeInterval(30)
                )
            ]
        )

        try persistence.save(archive)

        XCTAssertEqual(try persistence.load(), archive)
    }

    func testClearingJourneyPersistsAnEmptyArchive() {
        let persistence = InMemoryJourneyPersistence()
        let store = makeStore(persistence: persistence)
        store.add(makeResult())

        store.clearJourney()

        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertEqual(persistence.savedArchives.last?.entries, [])
    }

    func testLoadFailureStartsAUsableEmptyJourneyWithANotice() {
        let persistence = InMemoryJourneyPersistence(loadError: TestError.unreadable)

        let store = makeStore(persistence: persistence)

        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertNotNil(store.persistenceIssue)
    }

    private var now: Date {
        Date(timeIntervalSince1970: 1_786_201_200)
    }

    private func makeStore(persistence: InMemoryJourneyPersistence) -> AuraJourneyStore {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return AuraJourneyStore(
            persistence: persistence,
            calendar: calendar,
            now: { self.now }
        )
    }

    private func makeResult(
        id: UUID = UUID(),
        palette: [AuraPaletteColor] = [
            AuraPaletteColor(red: 1.00, green: 0.37, blue: 0.24),
            AuraPaletteColor(red: 0.57, green: 0.34, blue: 1.00),
            AuraPaletteColor(red: 0.16, green: 0.88, blue: 0.76)
        ]
    ) -> AuraAuditResult {
        AuraAuditResult(
            id: id,
            title: "Electric Tenderness",
            subtitle: "Bright energy with a soft center.",
            palette: palette,
            signals: ["warm", "open", "electric"],
            dailyQuest: "Give the compliment you almost kept.",
            sharePrompt: "Keep it or share it—you choose."
        )
    }
}

private final class InMemoryJourneyPersistence: AuraJourneyPersisting {
    var archive: AuraJourneyArchive?
    var savedArchives: [AuraJourneyArchive] = []
    let loadError: Error?

    init(archive: AuraJourneyArchive? = nil, loadError: Error? = nil) {
        self.archive = archive
        self.loadError = loadError
    }

    func load() throws -> AuraJourneyArchive? {
        if let loadError { throw loadError }
        return archive
    }

    func save(_ archive: AuraJourneyArchive) throws {
        self.archive = archive
        savedArchives.append(archive)
    }
}

private enum TestError: Error {
    case unreadable
}
