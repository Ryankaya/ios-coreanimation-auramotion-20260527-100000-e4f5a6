import UIKit
import QuartzCore

final class MorphingShapeLayer: CAShapeLayer {

    func morph(to newPath: CGPath,
               duration: CFTimeInterval,
               useSpring: Bool,
               completion: (() -> Void)? = nil) {
        CATransaction.begin()
        CATransaction.setCompletionBlock(completion)

        let anim: CAAnimation
        if useSpring {
            let spring = CASpringAnimation(keyPath: "path")
            spring.fromValue = self.path
            spring.toValue = newPath
            spring.duration = duration
            spring.damping = 12
            spring.stiffness = 200
            spring.mass = 1
            spring.initialVelocity = 0
            spring.fillMode = .forwards
            spring.isRemovedOnCompletion = false
            anim = spring
        } else {
            let basic = CABasicAnimation(keyPath: "path")
            basic.fromValue = self.path
            basic.toValue = newPath
            basic.duration = duration
            basic.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            basic.fillMode = .forwards
            basic.isRemovedOnCompletion = false
            anim = basic
        }

        self.path = newPath
        self.add(anim, forKey: "morphPath")
        CATransaction.commit()
    }

    func animateStrokeColor(to color: CGColor, duration: CFTimeInterval) {
        let anim = CABasicAnimation(keyPath: "strokeColor")
        anim.fromValue = self.strokeColor
        anim.toValue = color
        anim.duration = duration
        anim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        self.strokeColor = color
        self.add(anim, forKey: "strokeColor")
    }

    func animateFillColor(to color: CGColor, duration: CFTimeInterval) {
        let anim = CABasicAnimation(keyPath: "fillColor")
        anim.fromValue = self.fillColor
        anim.toValue = color
        anim.duration = duration
        anim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        self.fillColor = color
        self.add(anim, forKey: "fillColor")
    }

    func pulseScale(duration: CFTimeInterval) {
        let anim = CAKeyframeAnimation(keyPath: "transform.scale")
        anim.values = [1.0, 1.08, 0.95, 1.03, 1.0]
        anim.keyTimes = [0, 0.2, 0.5, 0.75, 1.0]
        anim.duration = duration
        anim.timingFunction = CAMediaTimingFunction(name: .easeOut)
        self.add(anim, forKey: "pulse")
    }
}
