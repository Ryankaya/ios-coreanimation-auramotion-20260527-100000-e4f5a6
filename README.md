# AuraMotion

A generative motion art studio that showcases the depth of **CoreAnimation** on iOS — demonstrating CAShapeLayer morphing, CAEmitterLayer particle systems, CAReplicatorLayer kaleidoscope patterns, and CADisplayLink-driven animations.

## Feature Highlights

| Studio | CoreAnimation API |
|--------|------------------|
| **Morph Studio** | `CAShapeLayer` path morphing, `CASpringAnimation`, `CABasicAnimation`, `CAKeyframeAnimation`, `CADisplayLink` hue cycling |
| **Particle Forge** | `CAEmitterLayer`, `CAEmitterCell`, additive `renderMode`, fire/sparkle/snow/aurora/galaxy modes |
| **Kaleidoscope** | `CAReplicatorLayer`, `instanceCount`, `instanceDelay`, `instanceAlphaOffset`, `instanceRedOffset/GreenOffset/BlueOffset`, `instanceTransform` |
| **Gallery** | `UIGraphicsImageRenderer` snapshot, `UserDefaults` persistence |

## Architecture

Strict **MVVM** throughout:
- **Models** — `AnimationPreset.swift`, `ArtworkItem` — value types, Codable
- **ViewModels** — `MorphViewModel`, `ParticleViewModel`, `ReplicatorViewModel`, `GalleryViewModel` — `@MainActor ObservableObject`
- **Views** — SwiftUI tabs; UIViewRepresentable bridges for live CALayer canvases
- **CALayers** — `MorphingShapeLayer`, `AuraEmitterLayer`, `ReplicatorLayerBuilder`, `ShapePathBuilder`

## CoreAnimation APIs Demonstrated

- `CAShapeLayer` — stroke, fill, lineCap, lineJoin, path animation
- `CASpringAnimation` — damping, stiffness, mass, initialVelocity
- `CABasicAnimation` — strokeColor, fillColor, transform.scale, transform.rotation.z
- `CAKeyframeAnimation` — pulse scale with keyTimes
- `CAAnimationGroup` — complex choreographed sequences
- `CATransaction` — completion blocks
- `CAGradientLayer` — animated background gradients
- `CAEmitterLayer` + `CAEmitterCell` — physics-based particle systems
- `CAReplicatorLayer` — instanceCount, instanceDelay, instanceTransform, color offsets
- `CADisplayLink` — 60fps hue cycling on the run loop

## Apple Documentation References

- [Core Animation Programming Guide](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Introduction/Introduction.html)
- [CAShapeLayer | Apple Developer](https://developer.apple.com/documentation/quartzcore/cashapelayer)
- [CAEmitterLayer | Apple Developer](https://developer.apple.com/documentation/quartzcore/caemitterlayer)
- [CAReplicatorLayer | Apple Developer](https://developer.apple.com/documentation/quartzcore/careplicatorlayer)
- [CASpringAnimation | Apple Developer](https://developer.apple.com/documentation/quartzcore/caspringanimation)
- [CADisplayLink | Apple Developer](https://developer.apple.com/documentation/quartzcore/cadisplaylink)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9

## Build

```bash
xcodegen generate
open AuraMotion.xcodeproj
```
