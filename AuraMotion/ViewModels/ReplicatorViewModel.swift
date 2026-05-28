import Foundation

@MainActor
final class ReplicatorViewModel: ObservableObject {
    @Published var pattern: ReplicatorPattern = .mandala
    @Published var hue: Double = 0.6
    @Published var speed: Double = 1.0
    @Published var radius: CGFloat = 100
    @Published var elementSize: CGFloat = 12
    @Published var rotatesInstances: Bool = true
    @Published var fadeInstances: Bool = true
}
