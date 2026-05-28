import UIKit

enum MorphShape: String, CaseIterable, Identifiable, Codable {
    case circle, star, heart, hexagon, triangle, cross
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum ParticleMode: String, CaseIterable, Identifiable, Codable {
    case fire, sparkle, snow, aurora, galaxy
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }

    var birthRate: Float {
        switch self {
        case .fire: return 200
        case .sparkle: return 80
        case .snow: return 60
        case .aurora: return 120
        case .galaxy: return 150
        }
    }

    var lifetime: Float {
        switch self {
        case .fire: return 1.5
        case .sparkle: return 2.0
        case .snow: return 5.0
        case .aurora: return 3.5
        case .galaxy: return 4.0
        }
    }

    var velocity: CGFloat {
        switch self {
        case .fire: return 200
        case .sparkle: return 120
        case .snow: return 50
        case .aurora: return 80
        case .galaxy: return 60
        }
    }

    var velocityRange: CGFloat {
        switch self {
        case .fire: return 80
        case .sparkle: return 60
        case .snow: return 20
        case .aurora: return 40
        case .galaxy: return 30
        }
    }

    var emissionRange: CGFloat { .pi * 2 }

    var scale: CGFloat {
        switch self {
        case .fire: return 0.06
        case .sparkle: return 0.04
        case .snow: return 0.05
        case .aurora: return 0.08
        case .galaxy: return 0.03
        }
    }

    var colors: [UIColor] {
        switch self {
        case .fire:  return [UIColor(red: 1, green: 0.6, blue: 0, alpha: 1),
                             UIColor(red: 1, green: 0.2, blue: 0, alpha: 1),
                             UIColor(red: 1, green: 0.9, blue: 0.3, alpha: 1)]
        case .sparkle: return [.white, UIColor(red: 0.9, green: 0.8, blue: 1, alpha: 1),
                               UIColor(red: 0.6, green: 0.8, blue: 1, alpha: 1)]
        case .snow:  return [.white, UIColor(red: 0.8, green: 0.9, blue: 1, alpha: 0.9)]
        case .aurora: return [UIColor(red: 0.2, green: 1, blue: 0.6, alpha: 1),
                              UIColor(red: 0.4, green: 0.6, blue: 1, alpha: 1),
                              UIColor(red: 0.8, green: 0.3, blue: 1, alpha: 1)]
        case .galaxy: return [UIColor(red: 0.7, green: 0.5, blue: 1, alpha: 1),
                              UIColor(red: 0.4, green: 0.7, blue: 1, alpha: 1),
                              .white]
        }
    }
}

enum ReplicatorPattern: String, CaseIterable, Identifiable, Codable {
    case mandala, helix, kaleidoscope, orbit, wave
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }

    var instanceCount: Int {
        switch self {
        case .mandala: return 12
        case .helix: return 24
        case .kaleidoscope: return 8
        case .orbit: return 16
        case .wave: return 30
        }
    }
}

struct ArtworkItem: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var sourceTab: String
    var createdAt: Date = Date()
    var imageData: Data?
}
