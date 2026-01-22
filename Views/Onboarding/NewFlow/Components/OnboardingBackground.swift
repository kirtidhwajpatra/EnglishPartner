import SwiftUI

struct OnboardingBackground: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            GeometryReader { geometry in
                let width = geometry.size.width
                let height = geometry.size.height
                
                // Top Right Cloud
                Circle()
                    .fill(Color(hex: "F2FBF9")) // Very light green/mint tinge
                    .frame(width: width * 0.8, height: width * 0.8)
                    .position(x: width * 0.8, y: height * 0.1)
                    .blur(radius: 60)
                
                // Bottom Left Cloud
                Circle()
                    .fill(Color(hex: "F2FBF9"))
                    .frame(width: width * 0.9, height: width * 0.9)
                    .position(x: width * 0.1, y: height * 0.9)
                    .blur(radius: 60)
                
                // Middle Right subtle blob
                Circle()
                    .fill(Color(hex: "FAFDFD"))
                    .frame(width: width * 0.6, height: width * 0.6)
                    .position(x: width * 0.9, y: height * 0.5)
                    .blur(radius: 40)
            }
        }
    }
}

// Hex Color Helper if not already available, or use custom colors


#Preview {
    OnboardingBackground()
}
