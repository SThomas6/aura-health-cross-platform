import SwiftUI

/// Pageable fullscreen viewer for symptom photos. Loads on demand from
/// `PhotoService`. Swipe between photos; tap to dismiss.
struct FullscreenPhotoViewer: View {
    let photoIds: [UUID]
    let startIndex: Int

    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int
    @State private var images: [UUID: UIImage] = [:]

    init(photoIds: [UUID], startIndex: Int) {
        self.photoIds = photoIds
        self.startIndex = startIndex
        self._currentIndex = State(initialValue: startIndex)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $currentIndex) {
                ForEach(Array(photoIds.enumerated()), id: \.element) { index, id in
                    photoView(for: id)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: photoIds.count > 1 ? .automatic : .never))

            VStack {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white, .black.opacity(0.5))
                            .padding()
                    }
                }
                Spacer()
            }
        }
        .onAppear { loadAll() }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func photoView(for id: UUID) -> some View {
        if let image = images[id] {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
        } else {
            ProgressView()
                .tint(.white)
                .task { await loadOne(id: id) }
        }
    }

    private func loadAll() {
        for id in photoIds where images[id] == nil {
            Task { await loadOne(id: id) }
        }
    }

    private func loadOne(id: UUID) async {
        if let image = PhotoService.shared.load(id: id) {
            images[id] = image
        }
    }
}
