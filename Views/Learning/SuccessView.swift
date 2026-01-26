
import SwiftUI

struct SuccessView: View {
    let word: String
    let onAction: () -> Void
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Success Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "BDE00E")) // Brand Lime
                        .frame(width: 200, height: 200)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(Color(hex: "06624A")) // Brand Dark Green
                }
                .scaleEffect(1.1)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: true)
                
                VStack(spacing: 16) {
                    Text("You've successfully learned")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Text("\"\(word)\"")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Color(hex: "06624A"))
                }
                
                Spacer()
                
                Button(action: onAction) {
                    Text("return to list")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 40)
                        .background(Color(hex: "06624A"))
                        .cornerRadius(8)
                }
                .padding(.bottom, 60)
            }
        }
    }
}

#Preview {
    SuccessView(word: "Security Check", onAction: {})
}
