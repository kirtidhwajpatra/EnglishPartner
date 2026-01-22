import SwiftUI

struct TextSearchingView: View {
    let onCancel: () -> Void
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Animation
                ZStack {
                    Circle()
                        .stroke(Color.ejLimeGreen.opacity(0.3), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating ? 1.2 : 0.8)
                        .opacity(isAnimating ? 0 : 1)
                        .animation(Animation.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: isAnimating)
                    
                    Circle()
                        .stroke(Color.ejLimeGreen.opacity(0.3), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating ? 1.2 : 0.8)
                        .opacity(isAnimating ? 0 : 1)
                        .animation(Animation.easeOut(duration: 1.5).repeatForever(autoreverses: false).delay(0.5), value: isAnimating)
                    
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.ejDarkerGreen)
                }
                .onAppear {
                    isAnimating = true
                }
                
                VStack(spacing: 12) {
                    Text("Searching for a chatter...")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.ejDarkerGreen)
                    
                    Text("Finding someone who is also\nlooking to chat right now")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(red: 1.0, green: 0.294, blue: 0.294))
                        .padding(.vertical, 16)
                        .padding(.horizontal, 50)
                        .background(Color(red: 0.992, green: 0.91, blue: 0.91))
                        .clipShape(Capsule())
                }
                .padding(.bottom, 60)
            }
        }
    }
}
