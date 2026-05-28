import SwiftUI

struct GalleryView: View {
    @EnvironmentObject var gallery: GalleryViewModel

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if gallery.artworks.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(gallery.artworks) { item in
                                ArtworkCell(item: item)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Gallery")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(white: 0.08))
            .toolbar {
                if !gallery.artworks.isEmpty {
                    EditButton()
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No saved artworks yet")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Use the camera button in each studio\nto save a snapshot.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

struct ArtworkCell: View {
    let item: ArtworkItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let data = item.imageData, let img = UIImage(data: data) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(white: 0.15))
                    .frame(height: 150)
                    .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
            }
            Text(item.name)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .lineLimit(1)
            Label(item.sourceTab, systemImage: "tag")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
