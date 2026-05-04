import SwiftUI
import PhotosUI

/// Photo attachments editor wired to real camera + photo-picker flows.
/// Photos are encrypted via `PhotoService` and referenced by UUID — the
/// view's `photoIds` binding holds the IDs, the encrypted bytes live on disk.
///
/// Caps at 3 photos per log to match the Android behavior.
struct PhotoAttachmentsEditor: View {
    @Binding var photoIds: [UUID]
    let maxCount: Int = 3

    @Environment(\.appLockController) private var lockController

    @State private var showCamera = false
    @State private var showCameraDeniedAlert = false
    @State private var pickerSelection: [PhotosPickerItem] = []
    @State private var showRemoveConfirm: UUID? = nil
    @State private var encryptError: String? = nil
    @State private var thumbnails: [UUID: UIImage] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            HStack {
                Text("Photos")
                    .font(AuraType.headline)
                Spacer()
                Text("\(photoIds.count) / \(maxCount)")
                    .font(AuraType.monoFootnote)
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
            }

            HStack(spacing: AuraSpacing.sm) {
                // Camera button — disabled when at the cap or unavailable.
                Button {
                    guard CameraAvailability.isCameraAvailable else {
                        showCameraDeniedAlert = true
                        return
                    }
                    lockController.suppressNextRelock()
                    showCamera = true
                } label: {
                    cameraOrGalleryLabel(symbol: "camera.fill", title: "Camera", style: .tonal)
                }
                .buttonStyle(.plain)
                .disabled(photoIds.count >= maxCount)
                .opacity(photoIds.count >= maxCount ? 0.4 : 1)

                // Gallery button — uses PhotosPicker (no permission needed).
                PhotosPicker(
                    selection: $pickerSelection,
                    maxSelectionCount: maxCount - photoIds.count,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    cameraOrGalleryLabel(symbol: "photo.on.rectangle", title: "Gallery", style: .outlined)
                }
                .disabled(photoIds.count >= maxCount)
                .opacity(photoIds.count >= maxCount ? 0.4 : 1)

                Spacer()
            }

            if !photoIds.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(photoIds, id: \.self) { id in
                            ZStack(alignment: .topTrailing) {
                                thumbnail(for: id)
                                Button { showRemoveConfirm = id } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.body)
                                        .foregroundStyle(.white, AuraPalette.error)
                                        .padding(2)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .scrollClipDisabled()
            }

            if let encryptError {
                Text(encryptError)
                    .font(AuraType.caption)
                    .foregroundStyle(AuraPalette.error)
            }

            Text("Photos are encrypted on your device and never leave it.")
                .font(AuraType.caption)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker(
                onImage: { image in
                    showCamera = false
                    saveCapturedImage(image)
                },
                onCancel: { showCamera = false }
            )
            .ignoresSafeArea()
        }
        .alert("Camera unavailable", isPresented: $showCameraDeniedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This device doesn't have a camera, or the simulator doesn't expose one.")
        }
        .confirmationDialog(
            "Remove this photo?",
            isPresented: Binding(
                get: { showRemoveConfirm != nil },
                set: { if !$0 { showRemoveConfirm = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                if let id = showRemoveConfirm {
                    PhotoService.shared.delete(id: id)
                    photoIds.removeAll { $0 == id }
                    thumbnails.removeValue(forKey: id)
                }
                showRemoveConfirm = nil
            }
            Button("Cancel", role: .cancel) { showRemoveConfirm = nil }
        }
        .onAppear { loadAllThumbnails() }
        .onChange(of: pickerSelection) { _, items in
            handlePicked(items)
        }
    }

    @ViewBuilder
    private func cameraOrGalleryLabel(symbol: String, title: String, style: PillButton.Style) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
            Text(title)
                .font(AuraType.headline)
        }
        .foregroundStyle(style == .filled || style == .tonal ? AuraPalette.onPrimaryContainer : AuraPalette.primary)
        .padding(.horizontal, AuraSpacing.md)
        .padding(.vertical, 10)
        .background(
            Capsule().fill(style == .tonal ? AuraPalette.primaryContainer : .clear)
        )
        .overlay(
            Capsule().strokeBorder(style == .outlined ? AuraPalette.primary : .clear, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func thumbnail(for id: UUID) -> some View {
        if let image = thumbnails[id] {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.6))
                .frame(width: 88, height: 88)
                .overlay(ProgressView())
                .task { await loadThumbnail(for: id) }
        }
    }

    private func loadAllThumbnails() {
        for id in photoIds where thumbnails[id] == nil {
            Task { await loadThumbnail(for: id) }
        }
    }

    private func loadThumbnail(for id: UUID) async {
        let image = PhotoService.shared.load(id: id)
        if let image { thumbnails[id] = image }
    }

    private func saveCapturedImage(_ image: UIImage) {
        do {
            let id = try PhotoService.shared.save(image: image)
            photoIds.append(id)
            thumbnails[id] = image
            encryptError = nil
        } catch {
            encryptError = "Couldn't save photo: \(error.localizedDescription)"
        }
    }

    private func handlePicked(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        Task {
            for item in items {
                guard photoIds.count < maxCount else { break }
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    saveCapturedImage(image)
                }
            }
            pickerSelection = []
        }
    }
}
