import SwiftUI

struct AppIconGenerator: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: "FFCED3")) // 로그인에서 사용한 동일한 핑크색
                .frame(width: 1024, height: 1024)
            
            Circle()
                .fill(Color.white)
                .frame(width: 80, height: 80)
                .offset(x: -160, y: -80)
            
            Circle()
                .fill(Color.white)
                .frame(width: 80, height: 80)
                .offset(x: 160, y: -80)
            
            Path { path in
                path.move(to: CGPoint(x: 300, y: 550))
                path.addQuadCurve(
                    to: CGPoint(x: 724, y: 550),
                    control: CGPoint(x: 512, y: 750)
                )
            }
            .stroke(Color.white, lineWidth: 40)
        }
        .frame(width: 1024, height: 1024)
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

struct AppIconGenerator_Previews: PreviewProvider {
    static var previews: some View {
        AppIconGenerator()
    }
} 