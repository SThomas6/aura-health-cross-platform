import SwiftUI

/// Photo attachments editor placeholder. UI-only in 1C; real PhotoKit /
/// AVFoundation / CryptoKit wiring lands in Phase 3.
/// Enforces the 3-photo cap visually (camera + gallery buttons disable
/// when full).
struct PhotoAttachmentsEditor: View {
    @Binding var photoIds: [UUID]
    let maxCount: Int = 3

    @State private var showCameraPlaceholder = false
    @State private var showRemoveConfirm: UUID? = nil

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
                PillButton(
                    symbol: "camera.fill",
                    title: "Camera",
                    style: .tonal,
                    action: { showCameraPlaceholder = true }
                )
                .disabled(photoIds.count >= maxCount)
                .opacity(photoIds.count >= maxCount ? 0.4 : 1)

                PillButton(
                    symbol: "photo.on.rectangle",
                    title: "Gallery",
                    style: .outlined,
                    action: { showCameraPlaceholder = true }
                )
                .disabled(photoIds.count >= maxCount)
                .opacity(photoIds.count >= maxCount ? 0.4 : 1)
                Spacer()
            }

            if !photoIds.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(photoIds, id: \.self) { id in
                            ZStack(alignment: .topTrailing) {
                                RoundedRectangle(cornerRadius: AuraRadius.md)
                                    .fill(AuraPalette.surfaceVariant.opacity(0.6))
                                    .frame(width: 88, height: 88)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .font(.title2)
                                            .foregroundStyle(AuraPalette.onSurfaceVariant)
                                    )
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

            Text("Photos are encrypted on your device and never leave it.")
                .font(AuraType.caption)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
        }
        .alert("Camera coming soon", isPresented: $showCameraPlaceholder) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Photo capture lands in the next phase. The placeholder lets you preview the layout.")
        }
        .confirmationDialog("Remove this photo?",
                            isPresented: Binding(
                                get: { showRemoveConfirm != nil },
                                set: { if !$0 { showRemoveConfirm = nil } }
                            ),
                            titleVisibility: .visible) {
            Button("Remove", role: .destructive) {
                if let id = showRemoveConfirm {
                    photoIds.removeAll { $0 == id }
                }
                showRemoveConfirm = nil
            }
            Button("Cancel", role: .cancel) { showRemoveConfirm = nil }
        }
    }
}

#Preview {
    @Previewable @State var ids: [UUID] = [UUID(), UUID()]
    return PhotoAttachmentsEditor(photoIds: $ids)
        .padding()
        .background(AuraPalette.background)
}
