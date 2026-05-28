import Foundation

@MainActor
final class ParticleViewModel: ObservableObject {
    @Published var mode: ParticleMode = .fire
    @Published var isActive: Bool = true
    @Published var birthRateMultiplier: Float = 1.0
    @Published var gravityY: CGFloat = -80
    @Published var showTrails: Bool = true
}
