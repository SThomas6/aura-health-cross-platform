import SwiftUI

/// Read-only photo strip used on `SymptomDetailView`. Loads encrypted
/// photos from `PhotoService` and shows the empty state when no photos
/// are attached. Tap a thumbnail to open the fullscreen viewer.
struct PhotoGallery: View {
    let photoIds: [UUID]

    @State private var thumbnails: [UUID: UIImage] = [:]
    @State private var fullscreenIndex: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: AuraSpacing.sm) {
            Text("Photos")
                .font(AuraType.footnote)
                .foregroundStyle(AuraPalette.onSurfaceVariant)
            if photoIds.isEmpty {
                HStack {
                    Image(systemName: "camera")
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    Text("No photos attached.")
                        .font(AuraType.subheadline)
                        .foregroundStyle(AuraPalette.onSurfaceVariant)
                    Spacer()
                }
                .padding(AuraSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                        .fill(AuraPalette.surfaceVariant.opacity(0.45))
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(photoIds.enumerated()), id: \.element) { index, id in
                            Button {
                                fullscreenIndex = index
                            } label: {
                                thumbnail(for: id)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollClipDisabled()
            }
        }
        .onAppear { loadAll() }
        .fullScreenCover(item: Binding(
            get: { fullscreenIndex.map { Index(value: $0) } },
            set: { fullscreenIndex = $0?.value }
        )) { idx in
            FullscreenPhotoViewer(
                photoIds: photoIds,
                startIndex: idx.value
            )
        }
    }

    @ViewBuilder
    private func thumbnail(for id: UUID) -> some View {
        if let image = thumbnails[id] {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: AuraRadius.md, style: .continuous)
                .fill(AuraPalette.surfaceVariant.opacity(0.6))
                .frame(width: 100, height: 100)
                .overlay(ProgressView())
                .task { await loadOne(id: id) }
        }
    }

    private func loadAll() {
        for id in photoIds where thumbnails[id] == nil {
            Task { await loadOne(id: id) }
        }
    }

    private func loadOne(id: UUID) async {
        if let image = PhotoService.shared.load(id: id) {
            thumbnails[id] = image
        }
    }

    /// `Identifiable` wrapper so `fullScreenCover(item:)` can drive on `Int`.
    private struct Index: Identifiable {
        let value: Int
        var id: Int { value }
    }
}
