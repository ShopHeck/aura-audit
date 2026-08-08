import SwiftUI

struct JourneyConstellationView: View {
    let days: [AuraJourneyDay]
    var size: CGFloat = 248

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.10), style: StrokeStyle(lineWidth: 1, dash: [4, 6]))
                .frame(width: size * 0.76, height: size * 0.76)

            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                let angle = Angle.degrees(Double(index) / Double(max(days.count, 1)) * 360 - 90)
                let color = nodeColor(at: index)

                Circle()
                    .fill(day.hasMoment ? color : AuraTheme.canvas)
                    .frame(width: day.isToday ? 24 : 20, height: day.isToday ? 24 : 20)
                    .overlay {
                        Circle()
                            .stroke(day.hasMoment ? color : AuraTheme.mutedInk, lineWidth: day.isToday ? 3 : 2)
                    }
                    .shadow(color: day.hasMoment ? color.opacity(0.55) : .clear, radius: 8)
                    .rotationEffect(-angle)
                    .offset(y: -size * 0.38)
                    .rotationEffect(angle)
            }

            Circle()
                .stroke(
                    AngularGradient(
                        colors: [AuraTheme.coral, AuraTheme.violet, AuraTheme.aqua, AuraTheme.coral],
                        center: .center
                    ),
                    lineWidth: 3
                )
                .frame(width: size * 0.76, height: size * 0.76)
                .opacity(0.88)

            AuraOrb(size: size * 0.34, isActive: true)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Seven day aura journey")
        .accessibilityValue("\(days.filter(\.hasMoment).count) days include a saved moment")
    }

    private func nodeColor(at index: Int) -> Color {
        [AuraTheme.coral, AuraTheme.violet, AuraTheme.aqua][index % 3]
    }
}

#Preview {
    JourneyConstellationView(
        days: (0..<7).map { index in
            AuraJourneyDay(
                date: Calendar.current.date(byAdding: .day, value: index, to: .now) ?? .now,
                hasMoment: index < 4,
                isToday: index == 6
            )
        }
    )
    .padding()
    .background(AuraTheme.canvas)
}
