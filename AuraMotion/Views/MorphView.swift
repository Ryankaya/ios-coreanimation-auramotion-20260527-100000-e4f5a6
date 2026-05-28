import SwiftUI
import UIKit
import QuartzCore

struct MorphCanvasView: UIViewRepresentable {
    let vm: MorphViewModel

    func makeUIView(context: Context) -> MorphUIView {
        MorphUIView()
    }

    func updateUIView(_ uiView: MorphUIView, context: Context) {
        uiView.apply(vm: vm)
    }
}

final class MorphUIView: UIView {
    private let shapeLayer = MorphingShapeLayer()
    private let glowLayer = MorphingShapeLayer()
    private var currentShape: MorphShape = .circle
    private var displayLink: CADisplayLink?
    private var hueOffset: CGFloat = 0
    private weak var currentVM: MorphViewModel?
    private var loopTimer: Timer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 0.06, alpha: 1)
        layer.cornerRadius = 20
        layer.masksToBounds = true

        glowLayer.fillColor = nil
        glowLayer.opacity = 0.3
        glowLayer.lineWidth = 12
        glowLayer.shadowOpacity = 1
        glowLayer.shadowRadius = 14
        glowLayer.shadowOffset = .zero
        layer.addSublayer(glowLayer)

        shapeLayer.fillColor = UIColor(hue: 0.6, saturation: 0.6, brightness: 0.9, alpha: 0.7).cgColor
        shapeLayer.strokeColor = UIColor(hue: 0.6, saturation: 0.8, brightness: 1, alpha: 1).cgColor
        shapeLayer.lineWidth = 3
        shapeLayer.lineCap = .round
        shapeLayer.lineJoin = .round
        layer.addSublayer(shapeLayer)

        startHueDisplay()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !bounds.isEmpty else { return }
        let path = ShapePathBuilder.path(for: currentShape, in: bounds)
        shapeLayer.path = path
        glowLayer.path = path
        shapeLayer.frame = bounds
        glowLayer.frame = bounds
    }

    func apply(vm: MorphViewModel) {
        currentVM = vm

        if vm.isAnimating && currentShape != vm.toShape {
            let newPath = ShapePathBuilder.path(for: vm.toShape, in: bounds)
            shapeLayer.morph(to: newPath, duration: vm.animationDuration, useSpring: vm.useSpringPhysics) { [weak self] in
                guard let self = self, let vm = self.currentVM else { return }
                self.shapeLayer.pulseScale(duration: 0.4)
                if vm.loopAnimation {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { vm.nextShape() }
                }
            }
            glowLayer.morph(to: newPath, duration: vm.animationDuration + 0.1, useSpring: vm.useSpringPhysics)
            currentShape = vm.toShape
        }

        shapeLayer.lineWidth = vm.lineWidth
        glowLayer.lineWidth = vm.lineWidth + 8

        if !vm.isAnimating {
            loopTimer?.invalidate(); loopTimer = nil
        }
    }

    private func startHueDisplay() {
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    @objc private func tick() {
        guard let vm = currentVM else { return }
        hueOffset = fmod(hueOffset + 0.002, 1.0)
        let strokeHue = fmod(vm.strokeColor + hueOffset, 1.0)
        let fillHue = fmod(vm.fillColor + hueOffset * 0.6, 1.0)
        shapeLayer.strokeColor = UIColor(hue: strokeHue, saturation: 0.85, brightness: 1, alpha: 1).cgColor
        glowLayer.strokeColor = UIColor(hue: strokeHue, saturation: 0.9, brightness: 1, alpha: 0.5).cgColor
        glowLayer.shadowColor = UIColor(hue: strokeHue, saturation: 1, brightness: 1, alpha: 1).cgColor
        shapeLayer.fillColor = UIColor(hue: fillHue, saturation: 0.5, brightness: 0.85, alpha: 0.55).cgColor
    }

    func snapshot() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        let img = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return img
    }
}

struct MorphView: View {
    @ObservedObject var vm: MorphViewModel
    @EnvironmentObject var gallery: GalleryViewModel
    @State private var canvasRef: MorphUIView?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Morph Studio")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                MorphCanvasView(vm: vm)
                    .frame(height: 300)
                    .padding(.horizontal)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                controlPanel
            }
            .padding(.vertical)
        }
        .background(Color(white: 0.08))
    }

    private var controlPanel: some View {
        VStack(spacing: 16) {
            shapePickerRow
            colorRow
            sliderRow
            toggleRow
            actionRow
        }
        .padding()
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var shapePickerRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("From → To", systemImage: "arrow.right.circle")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Picker("From", selection: $vm.fromShape) {
                    ForEach(MorphShape.allCases) { s in Text(s.displayName).tag(s) }
                }
                .pickerStyle(.menu)
                .tint(.purple)

                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)

                Picker("To", selection: $vm.toShape) {
                    ForEach(MorphShape.allCases) { s in Text(s.displayName).tag(s) }
                }
                .pickerStyle(.menu)
                .tint(.cyan)
            }
        }
    }

    private var colorRow: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading) {
                Label("Stroke Hue", systemImage: "pencil").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.strokeColor, in: 0...1)
                    .tint(Color(hue: vm.strokeColor, saturation: 0.8, brightness: 1))
            }
            VStack(alignment: .leading) {
                Label("Fill Hue", systemImage: "paintbucket").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.fillColor, in: 0...1)
                    .tint(Color(hue: vm.fillColor, saturation: 0.6, brightness: 0.9))
            }
        }
    }

    private var sliderRow: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading) {
                Label("Line \(String(format: "%.1f", vm.lineWidth))pt", systemImage: "line.3.horizontal").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.lineWidth, in: 1...10)
            }
            VStack(alignment: .leading) {
                Label("Duration \(String(format: "%.1f", vm.animationDuration))s", systemImage: "timer").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vm.animationDuration, in: 0.3...3.0)
            }
        }
    }

    private var toggleRow: some View {
        HStack(spacing: 24) {
            Toggle("Spring Physics", isOn: $vm.useSpringPhysics)
                .font(.subheadline).foregroundStyle(.white)
            Toggle("Loop", isOn: $vm.loopAnimation)
                .font(.subheadline).foregroundStyle(.white)
        }
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            Button {
                if vm.isAnimating { vm.stopAnimation() } else { vm.startAnimation() }
            } label: {
                Label(vm.isAnimating ? "Stop" : "Animate",
                      systemImage: vm.isAnimating ? "stop.fill" : "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(vm.isAnimating ? .red : .purple)

            Button {
                // snapshot handled by parent via overlay
            } label: {
                Image(systemName: "camera.fill")
            }
            .buttonStyle(.bordered)
            .tint(.cyan)
        }
    }
}
