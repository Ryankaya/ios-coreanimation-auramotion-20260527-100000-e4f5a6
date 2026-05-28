import UIKit
import QuartzCore

final class AuraEmitterLayer: CAEmitterLayer {

    private func makeParticleImage(color: UIColor, size: CGFloat = 8) -> CGImage? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setFillColor(color.cgColor)
            cg.fillEllipse(in: CGRect(x: 0, y: 0, width: size, height: size))
        }
        return img.cgImage
    }

    func configure(mode: ParticleMode, in bounds: CGRect, birthRateMultiplier: Float = 1) {
        self.emitterShape = .point
        self.emitterPosition = CGPoint(x: bounds.midX, y: bounds.midY * 1.6)
        self.renderMode = .additive

        var cells: [CAEmitterCell] = []
        for (i, color) in mode.colors.enumerated() {
            let cell = CAEmitterCell()
            cell.contents = makeParticleImage(color: color)
            cell.birthRate = mode.birthRate * birthRateMultiplier / Float(mode.colors.count)
            cell.lifetime = mode.lifetime
            cell.lifetimeRange = mode.lifetime * 0.4
            cell.velocity = mode.velocity
            cell.velocityRange = mode.velocityRange
            cell.emissionRange = mode.emissionRange
            cell.scale = mode.scale
            cell.scaleRange = mode.scale * 0.5
            cell.scaleSpeed = -mode.scale * 0.3
            cell.alphaSpeed = -0.6

            switch mode {
            case .fire:
                cell.yAcceleration = -120
                cell.emissionLongitude = -.pi / 2
                cell.emissionRange = .pi / 4
                cell.spin = CGFloat(i) * 0.3
                cell.spinRange = 1.0
            case .snow:
                cell.yAcceleration = 80
                cell.emissionLongitude = .pi / 2
                cell.emissionRange = .pi / 6
                cell.xAcceleration = 10
            case .sparkle:
                cell.yAcceleration = 20
            case .aurora:
                cell.yAcceleration = -30
                cell.xAcceleration = CGFloat(i % 2 == 0 ? 40 : -40)
            case .galaxy:
                cell.yAcceleration = 0
                cell.spin = 0.8
                cell.spinRange = 1.2
            }

            cells.append(cell)
        }
        self.emitterCells = cells
    }
}
