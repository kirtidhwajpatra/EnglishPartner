import SwiftUI

struct OnboardingSplashView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    @State private var animate = false
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Logo Container
                ZStack {
                    RoundedRectangle(cornerRadius: 35)
                        .fill(Color.ejLimeGreen)
                        .frame(width: 120, height: 120)
                        .shadow(color: Color.ejLimeGreen.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    AICompanionFace(state: .constant(.idle), color: .ejDarkerGreen)
                        .scaleEffect(1.2) // Adjust face size within the box
                }
                .scaleEffect(animate ? 1.0 : 0.8)
                .opacity(animate ? 1.0 : 0.0)
                
                Spacer()
                
                // Loading bar or similar footer if needed, for now just empty to match design
                // The design shows a simple centered logo
            }
        }
        .onAppear {
            // "Sweet" subtle animation
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6, blendDuration: 0)) {
                animate = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    viewModel.moveToNextStep()
                }
            }
        }
    }
}

#Preview {
    OnboardingSplashView(viewModel: OnboardingViewModel())
}
