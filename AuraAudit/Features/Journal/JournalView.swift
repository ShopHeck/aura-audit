import SwiftUI

struct JournalView: View {
    @ObservedObject var journeyStore: AuraJourneyStore

    var body: some View {
        ZStack {
            AuraBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Aura Journal")
                        .auraPageTitle()

                    Text("Your moments, kept private.")
                        .auraBodyCopy()
                        .padding(.top, 5)

                    if journeyStore.entries.isEmpty {
                        emptyState
                            .padding(.top, 34)
                    } else {
                        journalTimeline
                            .padding(.top, 28)

                        if let insight = journeyStore.recentToneInsight {
                            Label(insight, systemImage: "info.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AuraTheme.mutedInk)
                                .padding(17)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(AuraTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous))
                                .padding(.top, 18)
                        }
                    }

                    Label(
                        "Journal entries contain only generated words and colors stored on this device.",
                        systemImage: "lock.fill"
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .padding(.top, 28)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 18)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var journalTimeline: some View {
        VStack(spacing: 0) {
            ForEach(Array(journeyStore.entries.enumerated()), id: \.element.id) { index, entry in
                NavigationLink {
                    ResultView(
                        result: entry.result,
                        isQuestCompleted: journeyStore.isQuestCompleted(for: entry.id),
                        onQuestComplete: { journeyStore.completeQuest(for: entry.id) },
                        onRestart: nil
                    )
                } label: {
                    JournalTimelineRow(
                        entry: entry,
                        dateLabel: dateLabel(for: entry.createdAt),
                        isLast: index == journeyStore.entries.count - 1
                    )
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens the saved aura reading")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            JourneyConstellationView(days: journeyStore.journeyDays, size: 210)

            Text("Your first aura will appear here")
                .font(.title2.weight(.black))
                .foregroundStyle(AuraTheme.ink)
                .multilineTextAlignment(.center)

            Text("Each scan becomes a private moment you can revisit. There is no streak to lose and nothing is posted automatically.")
                .font(.body.weight(.medium))
                .foregroundStyle(AuraTheme.mutedInk)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                .stroke(AuraTheme.violet.opacity(0.28), lineWidth: 1)
        }
    }

    private func dateLabel(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Today"
        }

        return date.formatted(.dateTime.weekday(.abbreviated))
    }
}

private struct JournalTimelineRow: View {
    let entry: AuraJournalEntry
    let dateLabel: String
    let isLast: Bool

    private var leadColor: Color {
        entry.result.palette.first?.color ?? AuraTheme.coral
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Circle()
                    .fill(AuraTheme.canvas)
                    .frame(width: 20, height: 20)
                    .overlay(Circle().stroke(leadColor, lineWidth: 3))
                    .shadow(color: leadColor.opacity(0.45), radius: 6)

                if !isLast {
                    Rectangle()
                        .fill(.white.opacity(0.14))
                        .frame(width: 1)
                        .frame(minHeight: 112)
                }
            }
            .padding(.top, 19)

            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(dateLabel)
                        .foregroundStyle(leadColor)
                    Text("·")
                        .foregroundStyle(AuraTheme.mutedInk)
                    Text(entry.result.title)
                        .foregroundStyle(AuraTheme.ink)
                        .lineLimit(2)
                }
                .font(.headline.weight(.bold))

                HStack(spacing: 6) {
                    ForEach(Array(entry.result.palette.prefix(3).enumerated()), id: \.offset) { _, color in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(color.color)
                            .frame(width: 44, height: 28)
                    }

                    Spacer()

                    if entry.isQuestCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AuraTheme.sunshine)
                            .accessibilityLabel("Side quest complete")
                    }
                }

                Text(signalSummary)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AuraTheme.mutedInk)
                    .lineLimit(2)
            }
            .padding(17)
            .background(AuraTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.09), lineWidth: 1)
            }
            .padding(.bottom, isLast ? 0 : 12)
        }
        .contentShape(Rectangle())
    }

    private var signalSummary: String {
        entry.result.palette
            .prefix(3)
            .map { AuraSpectrumTone.nearest(to: $0).meaning.components(separatedBy: " · ").first ?? "vivid" }
            .joined(separator: " · ")
    }
}

#Preview {
    NavigationStack {
        JournalView(journeyStore: AuraJourneyStore())
    }
}
