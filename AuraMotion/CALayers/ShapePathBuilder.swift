import UIKit

enum ShapePathBuilder {
    static func path(for shape: MorphShape, in rect: CGRect) -> CGPath {
        let cx = rect.midX, cy = rect.midY
        let r = min(rect.width, rect.height) * 0.44
        switch shape {
        case .circle:
            return CGPath(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2), transform: nil)
        case .star:
            return starPath(center: CGPoint(x: cx, y: cy), outerRadius: r, innerRadius: r * 0.45, points: 5)
        case .heart:
            return heartPath(center: CGPoint(x: cx, y: cy), radius: r)
        case .hexagon:
            return polygonPath(center: CGPoint(x: cx, y: cy), radius: r, sides: 6)
        case .triangle:
            return polygonPath(center: CGPoint(x: cx, y: cy), radius: r, sides: 3)
        case .cross:
            return crossPath(center: CGPoint(x: cx, y: cy), radius: r)
        }
    }

    private static func starPath(center: CGPoint, outerRadius: CGFloat, innerRadius: CGFloat, points: Int) -> CGPath {
        let path = CGMutablePath()
        let step = CGFloat.pi * 2 / CGFloat(points)
        let halfStep = step / 2
        let start = -CGFloat.pi / 2
        for i in 0..<points {
            let outerAngle = start + step * CGFloat(i)
            let innerAngle = outerAngle + halfStep
            let outerPt = CGPoint(x: center.x + outerRadius * cos(outerAngle),
                                  y: center.y + outerRadius * sin(outerAngle))
            let innerPt = CGPoint(x: center.x + innerRadius * cos(innerAngle),
                                  y: center.y + innerRadius * sin(innerAngle))
            if i == 0 { path.move(to: outerPt) } else { path.addLine(to: outerPt) }
            path.addLine(to: innerPt)
        }
        path.closeSubpath()
        return path
    }

    private static func heartPath(center: CGPoint, radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let s = radius * 0.9
        let x = center.x, y = center.y + s * 0.1
        path.move(to: CGPoint(x: x, y: y + s * 0.4))
        path.addCurve(to: CGPoint(x: x - s, y: y - s * 0.3),
                      control1: CGPoint(x: x - s * 1.2, y: y + s * 0.6),
                      control2: CGPoint(x: x - s * 1.4, y: y - s * 0.2))
        path.addCurve(to: CGPoint(x: x, y: y - s * 0.5),
                      control1: CGPoint(x: x - s * 0.7, y: y - s * 0.9),
                      control2: CGPoint(x: x - s * 0.2, y: y - s * 0.9))
        path.addCurve(to: CGPoint(x: x + s, y: y - s * 0.3),
                      control1: CGPoint(x: x + s * 0.2, y: y - s * 0.9),
                      control2: CGPoint(x: x + s * 0.7, y: y - s * 0.9))
        path.addCurve(to: CGPoint(x: x, y: y + s * 0.4),
                      control1: CGPoint(x: x + s * 1.4, y: y - s * 0.2),
                      control2: CGPoint(x: x + s * 1.2, y: y + s * 0.6))
        path.closeSubpath()
        return path
    }

    private static func polygonPath(center: CGPoint, radius: CGFloat, sides: Int) -> CGPath {
        let path = CGMutablePath()
        let step = CGFloat.pi * 2 / CGFloat(sides)
        let start = -CGFloat.pi / 2
        for i in 0..<sides {
            let angle = start + step * CGFloat(i)
            let pt = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }

    private static func crossPath(center: CGPoint, radius: CGFloat) -> CGPath {
        let arm = radius * 0.35
        let r = radius * 0.9
        let path = CGMutablePath()
        path.move(to: CGPoint(x: center.x - arm, y: center.y - r))
        path.addLine(to: CGPoint(x: center.x + arm, y: center.y - r))
        path.addLine(to: CGPoint(x: center.x + arm, y: center.y - arm))
        path.addLine(to: CGPoint(x: center.x + r, y: center.y - arm))
        path.addLine(to: CGPoint(x: center.x + r, y: center.y + arm))
        path.addLine(to: CGPoint(x: center.x + arm, y: center.y + arm))
        path.addLine(to: CGPoint(x: center.x + arm, y: center.y + r))
        path.addLine(to: CGPoint(x: center.x - arm, y: center.y + r))
        path.addLine(to: CGPoint(x: center.x - arm, y: center.y + arm))
        path.addLine(to: CGPoint(x: center.x - r, y: center.y + arm))
        path.addLine(to: CGPoint(x: center.x - r, y: center.y - arm))
        path.addLine(to: CGPoint(x: center.x - arm, y: center.y - arm))
        path.closeSubpath()
        return path
    }
}
