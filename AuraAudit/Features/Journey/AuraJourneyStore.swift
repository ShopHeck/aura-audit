import Combine
import Foundation

@MainActor
final class AuraJourneyStore: ObservableObject {
    @Published private(set) var entries: [AuraJournalEntry]
    @Published private(set) var persistenceIssue: String?

    private let persistence: any AuraJourneyPersisting
    private let calendar: Calendar
    private let now: () -> Date

    init(
        persistence: any AuraJourneyPersisting = UserDefaultsAuraJourneyPersistence(),
        calendar: Calendar = .current,
        now: @escaping () -> Date = Date.init
    ) {
        self.persistence = persistence
        self.calendar = calendar
        self.now = now

        do {
            entries = try persistence.load()?.entries.sorted(by: Self.newestFirst) ?? []
        } catch {
            entries = []
            persistenceIssue = "Your earlier journey could not be opened. New moments will still stay on this device."
        }
    }

    var latestEntry: AuraJournalEntry? { entries.first }

    var weeklyMomentCount: Int {
        let validDates = entries
            .map(\.createdAt)
            .filter { $0 >= sevenDayStart && $0 <= now() }
            .map { calendar.startOfDay(for: $0) }
        return Set(validDates).count
    }

    var weeklyMomentumText: String {
        switch weeklyMomentCount {
        case 0: "Your next moment starts here, at your pace."
        case 1: "One moment this week, at your pace."
        default: "\(weeklyMomentCount) moments this week, at your pace."
        }
    }

    var journeyDays: [AuraJourneyDay] {
        let today = calendar.startOfDay(for: now())
        let momentDays = Set(entries.map { calendar.startOfDay(for: $0.createdAt) })

        return (-6...0).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
            return AuraJourneyDay(
                date: date,
                hasMoment: momentDays.contains(date),
                isToday: offset == 0
            )
        }
    }

    var discoveredTones: [AuraSpectrumTone] {
        var discovered = Set(entries.flatMap { entry in
            entry.result.palette.map(AuraSpectrumTone.nearest(to:))
        })

        if entries.contains(where: \.isQuestCompleted) {
            discovered.insert(.sunshineTrace)
        }

        return AuraSpectrumTone.allCases.filter(discovered.contains)
    }

    var recentToneInsight: String? {
        let tones = entries.prefix(7).flatMap { entry in
            Set(entry.result.palette.map(AuraSpectrumTone.nearest(to:)))
        }
        let counts = Dictionary(grouping: tones, by: { $0 }).mapValues(\.count)

        guard let highestCount = counts.values.max(), highestCount >= 2,
              let mostFrequentTone = AuraSpectrumTone.allCases.first(where: { counts[$0] == highestCount }) else {
            return nil
        }

        return "\(mostFrequentTone.insightName) appeared in \(highestCount) recent moments."
    }

    func add(_ result: AuraAuditResult, createdAt: Date? = nil) {
        guard !entries.contains(where: { $0.id == result.id }) else { return }

        entries.append(
            AuraJournalEntry(
                result: result,
                createdAt: createdAt ?? now(),
                questCompletedAt: nil
            )
        )
        entries.sort(by: Self.newestFirst)
        persist()
    }

    func isQuestCompleted(for resultID: UUID) -> Bool {
        entries.first(where: { $0.id == resultID })?.isQuestCompleted ?? false
    }

    func completeQuest(for resultID: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == resultID }),
              entries[index].questCompletedAt == nil else { return }

        entries[index].questCompletedAt = now()
        persist()
    }

    func clearJourney() {
        guard !entries.isEmpty else { return }
        entries.removeAll()
        persist()
    }

    private var sevenDayStart: Date {
        let today = calendar.startOfDay(for: now())
        return calendar.date(byAdding: .day, value: -6, to: today) ?? today
    }

    private func persist() {
        do {
            try persistence.save(AuraJourneyArchive(entries: entries))
            persistenceIssue = nil
        } catch {
            persistenceIssue = "This moment could not be saved. Please try again before closing the app."
        }
    }

    private static func newestFirst(_ lhs: AuraJournalEntry, _ rhs: AuraJournalEntry) -> Bool {
        lhs.createdAt > rhs.createdAt
    }
}
