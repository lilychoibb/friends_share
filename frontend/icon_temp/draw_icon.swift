import Foundation
import CoreGraphics
import CoreImage

func createSmileIcon() -> CGImage? {
    let width: Int = 1024
    let height: Int = 1024
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
    
    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo.rawValue
    ) else {
        return nil
    }
    
    context.setFillColor(red: 1.0, green: 0.81, blue: 0.83, alpha: 1.0) // FFCED3
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    
    context.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    context.fillEllipse(in: CGRect(x: 300, y: 500, width: 80, height: 80))
    context.fillEllipse(in: CGRect(x: 644, y: 500, width: 80, height: 80))
    
    context.setStrokeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    context.setLineWidth(40.0)
    context.beginPath()
    context.move(to: CGPoint(x: 300, y: 350))
    context.addQuadCurve(to: CGPoint(x: 724, y: 350), control: CGPoint(x: 512, y: 150))
    context.strokePath()
    
    return context.makeImage()
}

if let icon = createSmileIcon() {
    let url = URL(fileURLWithPath: "icon.png")
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, kUTTypePNG, 1, nil) else {
        print("Could not create destination")
        exit(1)
    }
    CGImageDestinationAddImage(destination, icon, nil)
    if !CGImageDestinationFinalize(destination) {
        print("Failed to write image")
        exit(1)
    }
    print("Icon successfully created at \(url.path)")
} else {
    print("Failed to create icon")
    exit(1)
} 