import SwiftUI

struct OnboardingOTPView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var focusedField: Int?
    
    // OTP length
    let otpLength = 6
    
    var body: some View {
        OnboardingLayout(
            stepIndex: 2,
            direction: viewModel.navigationDirection,
            onBack: { viewModel.moveToPreviousStep() }
        ) {
            VStack {
                OnboardingTitle("Enter verification code", subtitle: "We sent a code to \(viewModel.phoneNumber)")
                
                Spacer()
                
                ZStack {
                    // Hidden Input
                    TextField("", text: $viewModel.otpCode)
                        .keyboardType(.numberPad)
                        .focused($isKeyboardFocused)
                        .opacity(0)
                        .onChange(of: viewModel.otpCode) { newValue in
                            if newValue.count > otpLength {
                                viewModel.otpCode = String(newValue.prefix(otpLength))
                            }
                            // Auto-submit when filled
                            if newValue.count == otpLength {
                                viewModel.verifyOTP()
                            }
                        }
                    
                    // Visual Circles
                    HStack(spacing: 12) {
                        ForEach(0..<otpLength, id: \.self) { index in
                            ZStack {
                                Circle()
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.ejDarkerGreen, lineWidth: viewModel.otpCode.count == index ? 2 : 0)
                                    )
                                
                                if viewModel.otpCode.count > index {
                                    let char = String(Array(viewModel.otpCode)[index])
                                    Text(char)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.ejDarkerGreen)
                                }
                            }
                        }
                    }
                }
                .onTapGesture { isKeyboardFocused = true }
                
                if viewModel.showError, let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.top, 16)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Button(action: {
                    viewModel.sendOTP()
                }) {
                    Text("Resend Code")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .underline()
                }
                .padding(.top, 24)
                
                Spacer()
                
                OnboardingButton(
                    title: "Verify",
                    isDisabled: viewModel.otpCode.count < otpLength,
                    isLoading: viewModel.isLoading,
                    action: { viewModel.verifyOTP() }
                )
            }
        }
        .onAppear { isKeyboardFocused = true }
    }
    
    @FocusState private var isKeyboardFocused: Bool
}

#Preview {
    OnboardingOTPView(viewModel: OnboardingViewModel())
}
