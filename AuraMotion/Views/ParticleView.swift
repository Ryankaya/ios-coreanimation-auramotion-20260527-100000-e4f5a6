import SwiftUI
import UIKit
import QuartzCore

struct ParticleCanvasView: UIViewRepresentable {
    let vm: ParticleViewModel

    func makeUIView(context: Context) -> ParticleUIView {
        ParticleUIView()
    }

    func updateUIView(_ uiView: ParticleUIView, context: Context) {
        uiView.apply(vm: vm)
    }
}

final class ParticleUIView: UIView {
    private var emitterLayer = AuraEmitterLayer()
    private var bgGradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        layer.cornerRadius = 20
        layer.masksToBounds = true

        bgGradient.colors = [UIColor(white: 0.04, alpha: 1).cgColor, UIColor.black.cgColor]
        bgGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bgGradient.endPoint = CGPoint(x: 0.5, y: 1)
        layer.addSublayer(bgGradient)
        layer.addSublayer(emitterLayer)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        bgGradient.frame = bounds
        emitterLayer.frame = bounds
    }

    func apply(vm: ParticleViewModel) {
        emitterLayer.configure(mode: vm.mode, in: bounds, birthRateMultiplier: vm.birthRateMultiplier)
        emitterLayer.birthRate = vm.isActive ? 1 : 0

        let bgColor: UIColor
        switch vm.mode {
        case .fire:   bgColor = UIColor(red: 0.06, green: 0.02, blue: 0, alpha: 1)
        case .sparkle: bgColor = UIColor(red: 0.04, green: 0.02, blue: 0.08, alpha: 1)
        case .snow:   bgColor = UIColor(red: 0.02, green: 0.04, blue: 0.08, alpha: 1)
        case .aurora: bgColor = UIColor(red: 0, green: 0.04, blue: 0.06, alpha: 1)
        case .galaxy: bgColor = UIColor(red: 0.02, green: 0, blue: 0.06, alpha: 1)
        }
        bgGradient.colors = [bgColor.cgColor, UIColor.black.cgColor]
    }

    func snapshot() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        let img = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return img
    }
}

struct ParticleView: View {
    @ObservedObject var vm: ParticleViewModel
    @EnvironmentObject var gallery: GalleryViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Particle Forge")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                ParticleCanvasView(vm: vm)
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
            modeScroll
            slidersRow
            toggleRow
        }
        .padding()
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var modeScroll: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ParticleMode.allCases) { mode in
                    Button {
                        vm.mode = mode
                    } label: {
                        VStack(spacing: 4) {
                            Text(modeEmoji(mode)).font(.title2)
                            Text(mode.displayName).font(.caption2)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(vm.mode == mode ? Color.purple : Color(white: 0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func modeEmoji(_ m: ParticleMode) -> String {
        switch m {
        case .fire: return "🔥"
        case .sparkle: return "✨"
        case .snow: return "❄️"
        case .aurora: return "🌌"
        case .galaxy: return "🌀"
        }
    }

    private var slidersRow: some View {
        VStack(spacing: 10) {
            HStack {
                Label("Birth Rate ×\(String(format: "%.1f", vm.birthRateMultiplier))",
                      systemImage: "sparkles").font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            Slider(value: $vm.birthRateMultiplier, in: 0.1...3.0)
                .tint(.orange)
        }
    }

    private var toggleRow: some View {
        HStack {
            Toggle("Active", isOn: $vm.isActive)
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            Toggle("Trails", isOn: $vm.showTrails)
                .font(.subheadline)
                .foregroundStyle(.white)
        }
    }
}
