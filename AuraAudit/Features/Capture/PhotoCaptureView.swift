import PhotosUI
import SwiftUI
import UIKit

@MainActor
struct PhotoCaptureView: View {
    let onPhotoReady: (AuraPhoto) -> Void

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedPhoto: AuraPhoto?
    @State private var previewImage: UIImage?
    @State private var isImporting = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            AuraBackground(colors: [AuraTheme.coral, AuraTheme.violet, AuraTheme.aqua])

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header

                    if let previewImage {
                        photoPreview(previewImage)
                    } else {
                        captureStage
                    }

                    if let errorMessage {
                        errorPanel(errorMessage)
                    }

                    privacyNote
                }
                .padding(.horizontal, AuraTheme.pagePadding)
                .padding(.top, 30)
                .padding(.bottom, 38)
            }
        }
        .navigationTitle("Selfie")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedItem) { _, newValue in
            guard let newValue else { return }
            Task { await importPhoto(newValue) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(previewImage == nil ? "Pick your scan photo" : "Looking good")
                .auraPageTitle()

            Text(previewImage == nil
                 ? "A bright, front-facing selfie works best. You’ll review it before anything happens."
                 : "Use this photo for your aura reading, or choose another one.")
                .auraBodyCopy()
        }
    }

    private var captureStage: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(AuraTheme.surface)
                    .aspectRatio(0.92, contentMode: .fit)
                    .overlay {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(.white.opacity(0.09), lineWidth: 1)
                    }

                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(AuraTheme.violet.opacity(0.18))
                            .frame(width: 112, height: 112)
                        Image(systemName: "face.smiling.inverse")
                            .font(.system(size: 50, weight: .light))
                            .foregroundStyle(AuraTheme.violet)
                    }

                    VStack(spacing: 7) {
                        Text("One face, clear light")
                            .font(.title3.weight(.black))
                            .foregroundStyle(AuraTheme.ink)
                        Text("No perfect angle required.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AuraTheme.mutedInk)
                    }
                }

                if isImporting {
                    ZStack {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(AuraTheme.canvas.opacity(0.82))
                        ProgressView("Opening photo…")
                            .tint(.white)
                            .foregroundStyle(.white)
                    }
                }
            }

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label("Choose from Photos", systemImage: "photo.on.rectangle.angled")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        LinearGradient(
                            colors: [AuraTheme.coral, Color(red: 0.92, green: 0.25, blue: 0.42)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous))
            }
            .disabled(isImporting)

            Button {
                onPhotoReady(AuraPhoto(data: nil, source: .cameraPlaceholder))
            } label: {
                Label("Try a demo scan", systemImage: "wand.and.stars")
            }
            .buttonStyle(AuraButtonStyle(isProminent: false))
            .accessibilityIdentifier("cameraPlaceholderButton")
        }
    }

    private func photoPreview(_ image: UIImage) -> some View {
        VStack(spacing: 14) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .aspectRatio(0.86, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 30))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, AuraTheme.aqua)
                        .padding(16)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(AuraTheme.aqua.opacity(0.55), lineWidth: 2)
                }
                .accessibilityLabel("Selected selfie preview")

            Button {
                if let selectedPhoto {
                    onPhotoReady(selectedPhoto)
                }
            } label: {
                Label("Scan this photo", systemImage: "sparkles")
            }
            .buttonStyle(AuraButtonStyle())

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label("Choose another", systemImage: "arrow.triangle.2.circlepath")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(AuraTheme.elevatedSurface)
                    .clipShape(RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous)
                            .stroke(.white.opacity(0.16), lineWidth: 1)
                    }
            }
        }
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "eye.slash.fill")
                .foregroundStyle(AuraTheme.aqua)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text("Your photo isn’t the post")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuraTheme.ink)
                Text("Only the illustrated result card is prepared for sharing.")
                    .font(.footnote)
                    .foregroundStyle(AuraTheme.mutedInk)
            }
        }
        .padding(17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuraTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius, style: .continuous))
    }

    private func errorPanel(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
                .font(.callout.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuraTheme.danger.opacity(0.22))
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuraTheme.compactRadius, style: .continuous)
                .stroke(AuraTheme.danger.opacity(0.46), lineWidth: 1)
        }
    }

    private func importPhoto(_ item: PhotosPickerItem) async {
        isImporting = true
        errorMessage = nil
        defer { isImporting = false }

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  !data.isEmpty,
                  let image = UIImage(data: data) else {
                errorMessage = "That image couldn’t be opened. Try a different photo."
                return
            }

            selectedPhoto = AuraPhoto(data: data, source: .photoLibrary)
            previewImage = image
        } catch {
            errorMessage = "Photo import failed. Please try again from Photos."
        }
    }
}

#Preview {
    NavigationStack {
        PhotoCaptureView(onPhotoReady: { _ in })
    }
}
