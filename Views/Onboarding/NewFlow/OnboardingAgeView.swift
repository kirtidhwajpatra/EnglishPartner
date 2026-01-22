import SwiftUI

struct OnboardingAgeView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        OnboardingLayout(
            stepIndex: 4,
            direction: viewModel.navigationDirection,
            showProfileProgress: true,
            onBack: { viewModel.moveToPreviousStep() }
        ) {
            ZStack {
                OnboardingBackground()
                
                VStack {
                    Spacer()
                    
                    OnboardingTitle("Provide your age")
                    
                    // Liquid Glass Age Display
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.ultraThinMaterial) // Liquid Glass effect
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        
                        Text("\(viewModel.age)")
                            .font(.system(size: 80, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                    }
                    .frame(width: 160, height: 160)
                    .padding(.bottom, 40)
                    
                    // Apple Default Slider
                    Slider(value: $viewModel.ageDouble, in: 16...100, step: 1)
                        .accentColor(.ejDarkerGreen)
                        .padding(.horizontal, 40)
                    
                    Spacer()
                    
                    OnboardingButton(
                        title: "Submit",
                        action: { viewModel.completeOnboarding() }
                    )
                }
            }
        }
    }
}

#Preview {
    OnboardingAgeView(viewModel: OnboardingViewModel())
}
