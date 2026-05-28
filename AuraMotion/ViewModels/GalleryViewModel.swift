import UIKit
import Combine

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published var artworks: [ArtworkItem] = []

    private let storageKey = "auramotion.gallery"

    init() { load() }

    func save(image: UIImage, name: String, tab: String) {
        let item = ArtworkItem(
            name: name,
            sourceTab: tab,
            imageData: image.jpegData(compressionQuality: 0.85)
        )
        artworks.insert(item, at: 0)
        persist()
    }

    func delete(at offsets: IndexSet) {
        artworks.remove(atOffsets: offsets)
        persist()
    }

    private func persist() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(artworks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let items = try? JSONDecoder().decode([ArtworkItem].self, from: data) else { return }
        artworks = items
    }
}
