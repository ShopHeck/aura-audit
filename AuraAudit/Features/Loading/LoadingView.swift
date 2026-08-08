import SwiftUI

struct LoadingView: View {
    let photo: AuraPhoto?
    let faceValidator: any FaceValidationServicing
    let auditService: any AuraAuditGenerating
    let onComplete: (AuraAuditResult) -> Void
    let onRetry: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var messageIndex = 0
    @State private var errorMessage: String?
    @State private var didStart = false

    private let messages = [
        "Finding your dominant frequency…",
        "Checking the group-chat forecast…",
        "Polishing a highly specific compliment…",
        "Applying the kindness filter…",
        "Preparing your reveal…"
    ]

    var body: some View {
        ZStack {
            AuraBackground(colors: [AuraTheme.violet, AuraTheme.aqua, AuraTheme.coral])

            VStack(spacing: 0) {
                Spacer(minLength: 32)

                AuraOrb(size: 210, isActive: errorMessage == nil)

                VStack(spacing: 13) {
                    Text(errorMessage == nil ? "Reading your aura" : "The signal got fuzzy")
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                        .tracking(-0.8)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AuraTheme.ink)

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.body.weight(.medium))
                            .foregroundStyle(AuraTheme.mutedInk)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(messages[messageIndex])
                            .font(.title3.weight(.bold))
                            .foregroundStyle(AuraTheme.mutedInk)
                            .multilineTextAlignment(.center)
                            .contentTransition(.opacity)
                            .animation(reduceMotion ? nil : .easeOut(duration: 0.20), value: messageIndex)
                    }
                }
                .padding(.top, 16)

                if errorMessage == nil {
                    scanProgress
                        .padding(.top, 30)

                    HStack(spacing: 8) {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(AuraTheme.aqua)
                        Text("Your selfie is never added to the result card.")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AuraTheme.mutedInk)
                    }
                    .padding(.top, 24)
                } else {
                    Button(action: onRetry) {
                        Label("Choose another photo", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(AuraButtonStyle())
                    .padding(.top, 28)
                }

                Spacer(minLength: 34)
            }
            .padding(.horizontal, AuraTheme.pagePadding)
        }
        .navigationBarBackButtonHidden(errorMessage == nil)
        .task { await rotateMessages() }
        .task { await runAuditOnce() }
    }

    private var scanProgress: some View {
        HStack(spacing: 8) {
            ForEach(messages.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= messageIndex ? AuraTheme.aqua : AuraTheme.elevatedSurface)
                    .frame(maxWidth: .infinity)
                    .frame(height: 5)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Aura scan progress")
        .accessibilityValue("Step \(messageIndex + 1) of \(messages.count)")
    }

    private func rotateMessages() async {
        while !Task.isCancelled && errorMessage == nil {
            try? await Task.sleep(for: .milliseconds(760))
            guard !Task.isCancelled else { return }
            messageIndex = min(messageIndex + 1, messages.count - 1)
        }
    }

    private func runAuditOnce() async {
        guard !didStart else { return }
        didStart = true

        guard let photo else {
            errorMessage = "Choose a photo before starting the audit."
            return
        }

        do {
            try await Task.sleep(for: .milliseconds(620))
            let validation = try await faceValidator.validate(photo)
            guard validation.isValid else {
                errorMessage = validation.guidance
                return
            }

            let result = try await auditService.generateResult(for: photo)
            if !reduceMotion {
                try? await Task.sleep(for: .milliseconds(260))
            }
            onComplete(result)
        } catch {
            errorMessage = "We couldn’t finish this reading. Your photo is fine—please try again."
        }
    }
}

#Preview {
    NavigationStack {
        LoadingView(
            photo: AuraPhoto(data: nil, source: .cameraPlaceholder),
            faceValidator: MockFaceValidationService(),
            auditService: MockAuraAuditService(),
            onComplete: { _ in },
            onRetry: {}
        )
    }
}
