import SwiftUI

struct OnboardingNameView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var selectedTitle: String = "Mr"
    let titles = ["Mr", "Ms", "Mrs", "Dr"]
    
    var body: some View {
        OnboardingLayout(
            stepIndex: 3,
            direction: viewModel.navigationDirection,
            showProfileProgress: true,
            onBack: { viewModel.moveToPreviousStep() }
        ) {
            ZStack {
                OnboardingBackground()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        OnboardingTitle("Enter your name")
                        
                        // Custom Name Input Field
                        VStack(spacing: 8) {
                            HStack(spacing: 16) {
                                // Title Menu
                                Menu {
                                    ForEach(titles, id: \.self) { title in
                                        Button(title) {
                                            selectedTitle = title
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedTitle)
                                            .font(.system(size: 24, weight: .medium))
                                            .foregroundColor(.gray)
                                        Image(systemName: "arrowtriangle.down.fill")
                                            .font(.system(size: 10))
                                            .foregroundColor(.gray.opacity(0.5))
                                    }
                                }
                                
                                // Divider
                                Rectangle()
                                    .fill(Color.gray)
                                    .frame(width: 1, height: 24)
                                
                                // Name TextField
                                TextField("Enter your name here", text: $viewModel.firstName)
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundColor(.ejDarkerGreen)
                                    .textContentType(.name)
                            }
                            .padding(.bottom, 8)
                            
                            // Bottom Line
                            Rectangle()
                                .fill(Color.gray)
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 40)
                    }
                    
                    Spacer()
                    
                    OnboardingButton(
                        title: "Next",
                        isDisabled: viewModel.firstName.isEmpty,
                        action: { viewModel.moveToNextStep() }
                    )
                }
            }
        }
    }
}

#Preview {
    OnboardingNameView(viewModel: OnboardingViewModel())
}
