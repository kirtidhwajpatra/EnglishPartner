import SwiftUI
import Combine
import FirebaseAuth

class OnboardingViewModel: ObservableObject {
    // Flow State
    @Published var currentStep: OnboardingStep = .splash
    
    // User Data
    @Published var phoneNumber: String = ""
    @Published var otpCode: String = ""
    @Published var firstName: String = ""
    @Published var age: Int = 18
    
    // Auth State
    @Published var verificationID: String?
    
    // Slider Binding Helper
    var ageDouble: Double {
        get { Double(age) }
        set { age = Int(newValue) }
    }
    
    // UI State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    
    enum NavigationDirection {
        case forward
        case backward
    }
    
    @Published var navigationDirection: NavigationDirection = .forward
    
    enum OnboardingStep: CaseIterable {
        case splash
        case phone
        case otp
        case name
        case age
    }
    
    func moveToNextStep() {
        guard let currentIndex = OnboardingStep.allCases.firstIndex(of: currentStep),
              currentIndex < OnboardingStep.allCases.count - 1 else {
            return
        }
        navigationDirection = .forward
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            currentStep = OnboardingStep.allCases[currentIndex + 1]
        }
    }
    
    func moveToPreviousStep() {
        guard let currentIndex = OnboardingStep.allCases.firstIndex(of: currentStep),
              currentIndex > 0 else {
            return
        }
        navigationDirection = .backward
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            currentStep = OnboardingStep.allCases[currentIndex - 1]
        }
    }
    
    // MARK: - Auth Logic
    
    func sendOTP() {
        // Basic validation
        let cleanNumber = phoneNumber.replacingOccurrences(of: "-", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanNumber.count >= 10 else {
            self.errorMessage = "Please enter a valid phone number"
            self.showError = true
            return
        }
        
        let fullPhoneNumber = "+91" + cleanNumber // Assuming +91 hardcoded for now as per UI
        
        isLoading = true
        errorMessage = nil
        showError = false
        
        PhoneAuthProvider.provider().verifyPhoneNumber(fullPhoneNumber, uiDelegate: nil) { [weak self] verificationID, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                    print("Error sending OTP: \(error.localizedDescription)")
                    if let nsError = error as NSError? {
                        print("Error Code: \(nsError.code)")
                        print("Error Domain: \(nsError.domain)")
                        print("Error UserInfo: \(nsError.userInfo)")
                    }
                    return
                }
                
                self?.verificationID = verificationID
                self?.moveToNextStep()
            }
        }
    }
    
    func verifyOTP() {
        guard let verificationID = verificationID else {
            errorMessage = "Verification ID missing. Please request OTP again."
            showError = true
            return
        }
        
        isLoading = true
        errorMessage = nil
        showError = false
        
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: otpCode
        )
        
        Auth.auth().signIn(with: credential) { [weak self] authResult, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                    print("Error verifying OTP: \(error.localizedDescription)")
                    return
                }
                
                // Success!
                print("User signed in: \(authResult?.user.uid ?? "")")
                // Check if existing user or new user here if needed, or just proceed to profile setup
                self?.moveToNextStep()
            }
        }
    }
    
    func signInWithGoogle() {
        isLoading = true
        // Simulate Google Sign In
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isLoading = false
            // Skip to name step after Google sign in
            self.currentStep = .name
        }
    }
    
    func completeOnboarding() {
        isLoading = true
        // Here you would typically save the user profile (name, age, etc.) to Firestore
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            // Notify AuthManager to switch root view
            AuthManager.shared.completeOnboarding()
            
            // Backup notification
            NotificationCenter.default.post(name: NSNotification.Name("OnboardingCompleted"), object: nil)
        }
    }
}
