import SwiftUI
import Foundation

struct SplashScreen: View {
    @State private var isActive = false
    @State private var smileProgress: CGFloat = 0
    @State private var isAnimating = false
    
    let gradientColors = [
        Color(hex: "FFF9EA"),     // 위쪽 - 연한 크림색
        Color(hex: "FFF3E0"),     // 연한 오렌지/크림색
        Color(hex: "FFE0B2"),     // 연한 복숭아색
        Color(hex: "FFCCBC"),     // 연한 살구색
        Color(hex: "FFCDD2")      // 아래쪽 - 부드러운 핑크
    ]
    
    let gradientLocations: [NSNumber] = [0.0, 0.25, 0.5, 0.75, 1.0]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    gradient: Gradient(
                        stops: zip(gradientColors, gradientLocations).map { 
                            Gradient.Stop(color: $0.0, location: CGFloat($0.1.doubleValue))
                        }
                    ),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 24)
                            .offset(x: -20, y: 0)
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 24)
                            .offset(x: 20, y: 0)
                        
                        SmilePathDrawingShape(progress: smileProgress)
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .frame(width: 80, height: 40)
                            .offset(y: 30)
                    }
                    .frame(width: 100, height: 100)
                    
                    Text("프렌즈")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .fontDesign(.rounded)
                        .dynamicTypeSize(.xLarge ... .accessibility2)
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                startSmileAnimation()
            }
        }
    }
    
    private func startSmileAnimation() {
        smileProgress = 0
        
        let animation = Animation
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: true)
        
        withAnimation(animation) {
            smileProgress = 1.0
        }
    }
}

struct SmilePathDrawingShape: Shape {
    var progress: CGFloat
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        let startPoint = CGPoint(x: 0, y: height * 0.5)
        let control1 = CGPoint(x: width * 0.3, y: height * 0.9)
        let control2 = CGPoint(x: width * 0.7, y: height * 0.9)
        let endPoint = CGPoint(x: width, y: height * 0.5)
        
        let curvePoints = sampleCurvePoints(
            start: startPoint,
            control1: control1,
            control2: control2,
            end: endPoint,
            count: 100
        )
        
        let pointsToDraw = Int(CGFloat(curvePoints.count) * progress)
        
        if pointsToDraw > 0 {
            path.move(to: curvePoints[0])
            
            for i in 1..<min(pointsToDraw, curvePoints.count) {
                path.addLine(to: curvePoints[i])
            }
        }
        
        return path
    }
    
    private func sampleCurvePoints(
        start: CGPoint,
        control1: CGPoint,
        control2: CGPoint,
        end: CGPoint,
        count: Int
    ) -> [CGPoint] {
        var points = [CGPoint]()
        
        for i in 0..<count {
            let t = CGFloat(i) / CGFloat(count - 1)
            let point = cubicBezierPoint(t: t, start: start, control1: control1, control2: control2, end: end)
            points.append(point)
        }
        
        return points
    }
    
    private func cubicBezierPoint(
        t: CGFloat,
        start: CGPoint,
        control1: CGPoint,
        control2: CGPoint,
        end: CGPoint
    ) -> CGPoint {
        let x = cubicBezierValue(t: t, p0: start.x, p1: control1.x, p2: control2.x, p3: end.x)
        let y = cubicBezierValue(t: t, p0: start.y, p1: control1.y, p2: control2.y, p3: end.y)
        return CGPoint(x: x, y: y)
    }
    
    private func cubicBezierValue(t: CGFloat, p0: CGFloat, p1: CGFloat, p2: CGFloat, p3: CGFloat) -> CGFloat {
        let t2 = t * t
        let t3 = t2 * t
        let mt = 1 - t
        let mt2 = mt * mt
        let mt3 = mt2 * mt
        
        return p0 * mt3 + 3 * p1 * mt2 * t + 3 * p2 * mt * t2 + p3 * t3
    }
}

struct SmileShape: Shape {
    var progress: CGFloat
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        let startPoint = CGPoint(x: rect.minX, y: rect.midY)
        let endPoint = CGPoint(x: rect.maxX, y: rect.midY)
        
        let control1 = CGPoint(x: rect.width * 0.3, y: rect.maxY)
        let control2 = CGPoint(x: rect.width * 0.7, y: rect.maxY)
        
        path.move(to: startPoint)
        
        if progress < 1.0 {
            let currentEndX = startPoint.x + (endPoint.x - startPoint.x) * progress
            let currentEndY = startPoint.y
            
            if progress < 0.5 {
                let t = progress / 0.5
                let controlX = startPoint.x + (control1.x - startPoint.x) * t
                let controlY = startPoint.y + ((control1.y - startPoint.y) * t)
                
                path.addQuadCurve(
                    to: CGPoint(x: currentEndX, y: currentEndY),
                    control: CGPoint(x: controlX, y: controlY)
                )
            } else {
                path.addCurve(
                    to: CGPoint(x: currentEndX, y: currentEndY),
                    control1: control1,
                    control2: CGPoint(
                        x: control1.x + (control2.x - control1.x) * (progress - 0.5) / 0.5,
                        y: control1.y
                    )
                )
            }
        } else {
            path.addCurve(to: endPoint, control1: control1, control2: control2)
        }
        
        return path
    }
}

struct SplashScreen_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreen()
    }
} 
