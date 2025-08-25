import SwiftUI

struct AppColors {
    static let primaryPink = Color(hex: "FFE9EA")
    static let secondaryPink = Color(hex: "FFCED3")
    
    static let vividPink = Color(hex: "FF9FAA")
    static let deepPink = Color(hex: "FF7A8A")
    
    static let lightPurple = Color(hex: "F8E6FF")
    static let pastelPeach = Color(hex: "FFE6D9")
    static let softBlue = Color(hex: "E6F1FF")
    static let mintGreen = Color(hex: "E6FFF2")
    static let softYellow = Color(hex: "FFF8E6")
    
    static let lightOrange = Color(hex: "FFE6CC")
    static let lightRed = Color(hex: "FFE6E6")
    static let lightBrown = Color(hex: "F2E6D9")
    static let brightYellow = Color(hex: "FFFF99")
    static let softGreen = Color(hex: "CCFFCC")
    
    static func colorForMood(_ mood: MoodType) -> Color {
        switch mood {
        case .veryHappy: return softYellow
        case .happy: return pastelPeach
        case .neutral: return Color(hex: "E9EAEB")
        case .sad: return softBlue
        case .verySad: return lightPurple
        case .anxious: return lightOrange
        case .stressed: return lightRed
        case .tired: return lightBrown
        case .excited: return brightYellow
        case .relaxed: return softGreen
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
} 
