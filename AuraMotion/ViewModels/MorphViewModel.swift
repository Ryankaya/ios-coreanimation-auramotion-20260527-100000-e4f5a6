import Foundation
import Combine

@MainActor
final class MorphViewModel: ObservableObject {
    @Published var fromShape: MorphShape = .circle
    @Published var toShape: MorphShape = .star
    @Published var strokeColor: Double = 0.6   // hue 0‥1
    @Published var fillColor: Double = 0.8
    @Published var lineWidth: CGFloat = 3
    @Published var animationDuration: Double = 1.2
    @Published var isAnimating: Bool = false
    @Published var useSpringPhysics: Bool = true
    @Published var loopAnimation: Bool = true

    func startAnimation() { isAnimating = true }
    func stopAnimation() { isAnimating = false }

    func nextShape() {
        let all = MorphShape.allCases
        guard let idx = all.firstIndex(of: toShape) else { return }
        fromShape = toShape
        toShape = all[(idx + 1) % all.count]
    }
}
