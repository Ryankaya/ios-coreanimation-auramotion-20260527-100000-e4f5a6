import SwiftUI
import UIKit
import QuartzCore

struct ReplicatorCanvasView: UIViewRepresentable {
    let vm: ReplicatorViewModel

    func makeUIView(context: Context) -> ReplicatorUIView {
        ReplicatorUIView()
    }

    func updateUIView(_ uiView: ReplicatorUIView, context: Context) {
        uiView.apply(vm: vm)
    }
}

final class ReplicatorUIView: UIView {
    private var replicatorLayer: CAReplicatorLayer?
    private var instanceLayer: CALayer?
    private var bgGradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        layer.cornerRadius = 20
        layer.masksToBounds = true

        bgGradient.colors = [
            UIColor(white: 0.05, alpha: 1).cgColor,
            UIColor.black.cgColor
        ]
        bgGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bgGradient.endPoint = CGPoint(x: 0.5, y: 1)
        layer.addSublayer(bgGradient)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        bgGradient.frame = bounds
        replicatorLayer?.frame = bounds
    }

    func apply(vm: ReplicatorViewModel) {
        replicatorLayer?.removeFromSuperlayer()
        replicatorLayer = nil
        instanceLayer = nil

        guard bounds.width > 0 else { return }

        let result = ReplicatorLayerBuilder.build(
            pattern: vm.pattern,
            hue: vm.hue,
            radius: vm.radius,
            elementSize: vm.elementSize,
            rotatesInstances: vm.rotatesInstances,
            fadeInstances: vm.fadeInstances,
            bounds: bounds
        )

        let rep = result.replicator
        rep.frame = bounds
        layer.addSublayer(rep)
        replicatorLayer = rep
        instanceLayer = result.instance

        let rot = result.rotation
        rot.duration = max(0.5, 9.0 - vm.speed * 4)
        rep.add(rot, forKey: "rotation")

        let instanceRot = CABasicAnimation(keyPath: "transform.rotation.z")
        instanceRot.fromValue = 0
        instanceRot.toValue = CGFloat.pi * 2 * (vm.rotatesInstances ? -1 : 1)
        instanceRot.duration = max(0.4, 6.0 - vm.speed * 3)
        instanceRot.repeatCount = .infinity
        result.instance.add(instanceRot, forKey: "selfRotation")

        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.fromValue = 0.8
        pulse.toValue = 1.2
        pulse.duration = 1.5 - vm.speed * 0.3
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        result.instance.add(pulse, forKey: "pulse")

        bgGradient.frame = bounds
    }

    func snapshot() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        let img = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return img
    }
}

struct ReplicatorView: View {
    @ObservedObject var vm: ReplicatorViewModel
    @EnvironmentObject var gallery: GalleryViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Kaleidoscope")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                ReplicatorCanvasView(vm: vm)
                    .frame(height: 320)
                    .padding(.horizontal)

                controlPanel
            }
            .padding(.vertical)
        }
        .background(Color(white: 0.08))
    }

    private var controlPanel: some View {
        VStack(spacing: 16) {
            patternPicker
            colorRow
            sizeRow
            toggleRow
        }
        .padding()
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var patternPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Pattern", systemImage: "circle.hexagongrid").font(.caption).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ReplicatorPattern.allCases) { p in
                        Button {
                            vm.pattern = p
                        } label: {
                            Text(p.displayName)
                                .font(.subheadline)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(vm.pattern == p ? Color.purple : Color(white: 0.2))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.white)
                    }
                }
            }
        }
    }

    private var colorRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Hue \(String(format: "%.0f°", vm.hue * 360))",
                  systemImage: "paintpalette").font(.caption).foregroundStyle(.secondary)
            Slider(value: $vm.hue, in: 0...1)
                .tint(Color(hue: vm.hue, saturation: 0.9, brightness: 1))
        }
    }

    private var sizeRow: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Radius \(Int(vm.radius))pt", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.radius, in: 40...180)
            }
            VStack(alignment: .leading, spacing: 6) {
                Label("Speed \(String(format: "%.1f", vm.speed))×", systemImage: "speedometer")
                    .font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.speed, in: 0.2...2.0)
                    .tint(.cyan)
            }
        }
    }

    private var toggleRow: some View {
        HStack {
            Toggle("Self-Rotate", isOn: $vm.rotatesInstances)
                .font(.subheadline).foregroundStyle(.white)
            Spacer()
            Toggle("Fade", isOn: $vm.fadeInstances)
                .font(.subheadline).foregroundStyle(.white)
        }
    }
}
