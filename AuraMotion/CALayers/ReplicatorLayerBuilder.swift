import UIKit
import QuartzCore

enum ReplicatorLayerBuilder {

    static func build(pattern: ReplicatorPattern,
                      hue: Double,
                      radius: CGFloat,
                      elementSize: CGFloat,
                      rotatesInstances: Bool,
                      fadeInstances: Bool,
                      bounds: CGRect) -> (replicator: CAReplicatorLayer, instance: CALayer, rotation: CABasicAnimation) {

        let replicator = CAReplicatorLayer()
        replicator.frame = bounds
        replicator.masksToBounds = false

        let count = pattern.instanceCount
        let angleStep = CGFloat.pi * 2 / CGFloat(count)

        replicator.instanceCount = count
        replicator.instanceDelay = pattern == .helix || pattern == .wave ? 0.06 : 0

        var transform = CATransform3DIdentity
        if rotatesInstances {
            transform = CATransform3DRotate(transform, angleStep, 0, 0, 1)
        }

        switch pattern {
        case .helix:
            replicator.instanceTransform = CATransform3DTranslate(CATransform3DRotate(CATransform3DIdentity, angleStep, 0, 0, 1), radius * 0.1, 0, 0)
        case .wave:
            replicator.instanceTransform = CATransform3DTranslate(CATransform3DIdentity, elementSize * 1.4, 0, 0)
        default:
            replicator.instanceTransform = transform
        }

        if fadeInstances {
            replicator.instanceAlphaOffset = -Float(1.0 / Double(count)) * 0.5
        }

        let color = UIColor(hue: hue, saturation: 0.85, brightness: 1.0, alpha: 1.0)
        let endColor = UIColor(hue: fmod(hue + 0.3, 1.0), saturation: 0.7, brightness: 0.9, alpha: 1.0)
        replicator.instanceColor = color.cgColor
        replicator.instanceRedOffset = Float((endColor.cgColor.components?[0] ?? 0) - (color.cgColor.components?[0] ?? 0)) / Float(count)
        replicator.instanceGreenOffset = Float((endColor.cgColor.components?[1] ?? 0) - (color.cgColor.components?[1] ?? 0)) / Float(count)
        replicator.instanceBlueOffset = Float((endColor.cgColor.components?[2] ?? 0) - (color.cgColor.components?[2] ?? 0)) / Float(count)

        let instance = buildInstanceLayer(pattern: pattern, size: elementSize, hue: hue, bounds: bounds, radius: radius)
        replicator.addSublayer(instance)

        let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.fromValue = 0
        rotation.toValue = CGFloat.pi * 2
        rotation.duration = 8.0
        rotation.repeatCount = .infinity

        return (replicator, instance, rotation)
    }

    private static func buildInstanceLayer(pattern: ReplicatorPattern,
                                           size: CGFloat,
                                           hue: Double,
                                           bounds: CGRect,
                                           radius: CGFloat) -> CALayer {
        let color = UIColor(hue: hue, saturation: 0.9, brightness: 1.0, alpha: 0.9)

        switch pattern {
        case .mandala, .kaleidoscope:
            let layer = CAShapeLayer()
            layer.path = CGPath(ellipseIn: CGRect(x: -size/2, y: -size/2, width: size, height: size), transform: nil)
            layer.fillColor = color.withAlphaComponent(0.8).cgColor
            layer.strokeColor = color.cgColor
            layer.lineWidth = 1
            layer.position = CGPoint(x: bounds.midX + radius, y: bounds.midY)
            return layer

        case .helix:
            let layer = CAShapeLayer()
            let rect = CGRect(x: -size * 0.4, y: -size * 1.2, width: size * 0.8, height: size * 2.4)
            layer.path = CGPath(ellipseIn: rect, transform: nil)
            layer.fillColor = color.withAlphaComponent(0.7).cgColor
            layer.position = CGPoint(x: bounds.midX, y: bounds.midY - radius)
            return layer

        case .orbit:
            let layer = CAShapeLayer()
            let starPath = ShapePathBuilder.path(for: .star, in: CGRect(x: -size/2, y: -size/2, width: size, height: size))
            layer.path = starPath
            layer.fillColor = color.cgColor
            layer.position = CGPoint(x: bounds.midX + radius, y: bounds.midY)
            return layer

        case .wave:
            let layer = CAShapeLayer()
            layer.path = CGPath(rect: CGRect(x: -size * 0.3, y: -size, width: size * 0.6, height: size * 2), transform: nil)
            layer.fillColor = color.withAlphaComponent(0.75).cgColor
            layer.position = CGPoint(x: bounds.midX - radius, y: bounds.midY)
            return layer
        }
    }
}
