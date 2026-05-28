import SwiftUI

struct ContentView: View {
    @StateObject private var morphVM = MorphViewModel()
    @StateObject private var particleVM = ParticleViewModel()
    @StateObject private var replicatorVM = ReplicatorViewModel()
    @StateObject private var galleryVM = GalleryViewModel()

    var body: some View {
        TabView {
            MorphView(vm: morphVM)
                .environmentObject(galleryVM)
                .tabItem { Label("Morph", systemImage: "waveform.path") }

            ParticleView(vm: particleVM)
                .environmentObject(galleryVM)
                .tabItem { Label("Particles", systemImage: "sparkles") }

            ReplicatorView(vm: replicatorVM)
                .environmentObject(galleryVM)
                .tabItem { Label("Kaleidoscope", systemImage: "circle.hexagongrid.fill") }

            GalleryView()
                .environmentObject(galleryVM)
                .tabItem { Label("Gallery", systemImage: "photo.stack") }
        }
        .preferredColorScheme(.dark)
    }
}
