import SwiftUI
import Combine

// MARK: - 1. STATES
enum AIState {
    case idle       // Casual looking around
    case searching  // Rapid scanning + Rotating ring
    case connected  // Happy / Success
}

// MARK: - 2. MAIN COMPONENT
    // MARK: - 2. MAIN COMPONENT
struct AICompanionFace: View {
    @Binding var state: AIState
    var color: Color = .ejDarkerGreen
    var isOutlined: Bool = false
    
    // Animation States
    @State private var lookOffset: CGSize = .zero
    @State private var isBlinking = false
    @State private var scannerRotation = 0.0
    
    // Timers
    let lookTimer = Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()
    let blinkTimer = Timer.publish(every: 4.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 1. SCANNER RING (Only in Searching Mode)
            if state == .searching {
                Circle()
                    .trim(from: 0, to: 0.75)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [.cyan, .purple, .clear]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    // Increased frame slightly to clear the new star shape
                    .frame(width: 150, height: 150)
                    .rotationEffect(.degrees(scannerRotation))
                    .onAppear {
                        scannerRotation = 0
                        withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                            scannerRotation = 360
                        }
                    }
            }
            
            // 2. THE FACE BASE (Head) - REPLACED WITH SVG SHAPE
            Group {
                if isOutlined {
                    SVGStarShape()
                        .stroke(color, lineWidth: 3)
                } else {
                    SVGStarShape()
                        .fill(color)
                }
            }
            .frame(width: 140, height: 140)
            // 🔥 THE MAGIC: Head follows eyes (30% strength)
            .offset(x: lookOffset.width * 0.3, y: lookOffset.height * 0.3)
            // 🔥 EXTRA COOL: Slight tilt in the direction of look
            .rotationEffect(.degrees(Double(lookOffset.width) * 0.1))
            
            // 3. THE EYES CONTAINER
            HStack(spacing: 4) {
                SmoothEyeView(
                    lookOffset: lookOffset,
                    isBlinking: isBlinking,
                    isHappy: state == .connected
                )
                
                SmoothEyeView(
                    lookOffset: lookOffset,
                    isBlinking: isBlinking,
                    isHappy: state == .connected
                )
            }
            // Eyes also need to move with the head + their own movement
            .offset(x: lookOffset.width * 0.3, y: lookOffset.height * 0.3)
            .rotationEffect(.degrees(Double(lookOffset.width) * 0.1))
        }
        // MARK: - BEHAVIOR LOGIC
        .onReceive(lookTimer) { _ in
            performLookBehavior()
        }
        .onReceive(blinkTimer) { _ in
            performBlink()
        }
        .onChange(of: state) { newState in
            if newState != .searching {
                scannerRotation = 0
            }
            if newState == .connected {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    lookOffset = .zero
                }
            }
        }
    }
    
    // MARK: - LOGIC FUNCTIONS
    
    func performLookBehavior() {
        guard state != .connected else { return }
        
        // Dynamic Timing
        let isSearching = state == .searching
        let range: CGFloat = isSearching ? 22 : 15
        
        let x = CGFloat.random(in: -range...range)
        let y = CGFloat.random(in: -range...range)
        
        // Smoother spring for the head follow effect
        let animation: Animation = isSearching
            ? .interpolatingSpring(stiffness: 170, damping: 15)
            : .interpolatingSpring(stiffness: 50, damping: 12)
            
        withAnimation(animation) {
            lookOffset = CGSize(width: x, height: y)
        }
        
        // Double Take Logic
        if Bool.random() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                let x2 = CGFloat.random(in: -range...range)
                withAnimation(animation) {
                    lookOffset = CGSize(width: x2, height: y)
                }
            }
        }
    }
    
    func performBlink() {
        guard state != .connected else { return }
        
        withAnimation(.easeOut(duration: 0.1)) {
            isBlinking = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                isBlinking = false
            }
        }
    }
}

// MARK: - 3. SMOOTH EYE SUB-COMPONENT
struct SmoothEyeView: View {
    var lookOffset: CGSize
    var isBlinking: Bool
    var isHappy: Bool
    
    var body: some View {
        ZStack {
            // 1. SCLERA
            Circle()
                .fill(Color.white)
                .frame(width: 38, height: 38)
                .scaleEffect(y: isHappy ? 0.0 : 1.0)
            
            // 2. HAPPY ARC
            if isHappy {
                Circle()
                    .trim(from: 0.5, to: 1.0)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 25, height: 25)
                    .rotationEffect(.degrees(180))
                    .offset(y: 5)
            } else {
                // 3. PUPIL GROUP
                ZStack {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 20, height: 20)
                }
                .offset(lookOffset) // The pupil moves full distance
                .mask(
                    Circle().frame(width: 38, height: 38)
                )
            }
        }
        .scaleEffect(x: isBlinking ? 1.1 : 1.0, y: isBlinking ? 0.1 : 1.0)
    }
}

// MARK: - 4. THE CUSTOM SVG SHAPE (UPDATED)
struct SVGStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Updated dimensions from new SVG
        let refWidth: CGFloat = 121.0
        let refHeight: CGFloat = 119.0
        
        // Compute ratios
        let scaleX = rect.width / refWidth
        let scaleY = rect.height / refHeight
        let transform = CGAffineTransform(scaleX: scaleX, y: scaleY)

        func p(_ x: Double, _ y: Double) -> CGPoint {
            return CGPoint(x: x, y: y).applying(transform)
        }

        path.move(to: p(42.5205, 11.4131))
        path.addCurve(to: p(77.6611, 11.4131), control1: p(49.7158, -3.13716), control2: p(70.4658, -3.13714))
        path.addLine(to: p(77.873, 11.8408))
        path.addLine(to: p(78.3105, 11.6494))
        path.addCurve(to: p(105.23, 34.2373), control1: p(93.1751, 5.12835), control2: p(109.071, 18.4662))
        path.addLine(to: p(105.117, 34.7012))
        path.addLine(to: p(105.576, 34.8359))
        path.addLine(to: p(106.563, 35.125))
        path.addCurve(to: p(112.508, 68.833), control1: p(121.737, 39.5659), control2: p(125.247, 59.4698))
        path.addCurve(to: p(112.129, 70.9795), control1: p(111.828, 69.3323), control2: p(111.661, 70.2779))
        path.addCurve(to: p(95.0146, 100.622), control1: p(120.898, 84.1352), control2: p(110.793, 101.639))
        path.addLine(to: p(93.9873, 100.557))
        path.addLine(to: p(93.5107, 100.525))
        path.addLine(to: p(93.458, 101))
        path.addCurve(to: p(60.4365, 113.02), control1: p(91.6731, 117.134), control2: p(72.1744, 124.231))
        path.addLine(to: p(60.0908, 112.689))
        path.addLine(to: p(59.7461, 113.02))
        path.addCurve(to: p(26.7236, 101), control1: p(48.0082, 124.231), control2: p(28.5085, 117.134))
        path.addLine(to: p(26.6709, 100.525))
        path.addLine(to: p(26.1943, 100.557))
        path.addCurve(to: p(8.62402, 70.123), control1: p(9.99596, 101.6), control2: p(-0.379164, 83.6294))
        path.addLine(to: p(8.88867, 69.7256))
        path.addLine(to: p(8.50391, 69.4434))
        path.addCurve(to: p(14.6064, 34.8359), control1: p(-4.57585, 59.8307), control2: p(-0.97221, 39.3953))
        path.addLine(to: p(15.0645, 34.7012))
        path.addLine(to: p(14.9512, 34.2373))
        path.addCurve(to: p(41.8711, 11.6494), control1: p(11.1106, 18.4663), control2: p(27.0066, 5.12849))
        path.addLine(to: p(42.3086, 11.8408))
        path.addLine(to: p(42.5205, 11.4131))
        path.closeSubpath()

        return path
    }
}
// MARK: - 5. HELPER EXTENSIONS
//extension Color {
//    init(hex: String) {
//        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
//        var int: UInt64 = 0
//        Scanner(string: hex).scanHexInt64(&int)
//        let a, r, g, b: UInt64
//        switch hex.count {
//        case 3: // RGB (12-bit)
//            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
//        case 6: // RGB (24-bit)
//            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
//        case 8: // ARGB (32-bit)
//            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
//        default:
//            (a, r, g, b) = (1, 1, 1, 0)
//        }
//
//        self.init(
//            .sRGB,
//            red: Double(r) / 255,
//            green: Double(g) / 255,
//            blue:  Double(b) / 255,
//            opacity: Double(a) / 255
//        )
//    }
//}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        AICompanionFace(state: .constant(.idle))
            .scaleEffect(2)
    }
}
