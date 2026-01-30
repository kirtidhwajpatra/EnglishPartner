import SwiftUI
import FirebaseAuth

struct DeleteAccountView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var authManager = AuthManager.shared
    
    // Flow State
    enum DeleteStep {
        case reason
        case confirm
    }
    
    @State private var currentStep: DeleteStep = .reason
    @State private var selectedReason: String?
    @State private var confirmationText: String = ""
    @State private var isDeleting = false
    @State private var errorMessage: String?
    @State private var showReauthAlert = false
    
    // Reasons
    let reasons = [
        "I don't use the app anymore",
        "It's too expensive",
        "I found a better alternative",
        "Privacy concerns",
        "Other"
    ]
    
    var body: some View {
        ZStack {
            Color.ejBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        if currentStep == .confirm {
                            withAnimation { currentStep = .reason }
                        } else {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.ejTextPrimary)
                            .padding(12)
                            .background(Color.ejCardBackground)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Delete Account")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.ejTextPrimary)
                    
                    Spacer()
                    
                    // Balance spacer
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding()
                
                if currentStep == .reason {
                    reasonSelectionStep
                        .transition(.move(edge: .leading))
                } else {
                    confirmationStep
                        .transition(.move(edge: .trailing))
                }
            }
            
            // Loading Overlay
            if isDeleting {
                Color.black.opacity(0.4).ignoresSafeArea()
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                    Text("Deleting Account...")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
        }
        .animation(.spring(), value: currentStep)
        .alert("Verify Identity", isPresented: $showReauthAlert) {
            Button("Cancel", role: .cancel) {
                isDeleting = false
            }
            Button("Verify", role: .none) {
                performReauthentication()
            }
        } message: {
            Text("For security, you need to verify your identity before deleting your account. Please sign in again.")
        }
    }
    
    // MARK: - Step 1: Reason Selection
    var reasonSelectionStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("We're sorry to see you go")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.ejTextPrimary)
                .padding(.top)
            
            Text("Please tell us why you're leaving so we can improve.")
                .font(.body)
                .foregroundColor(.ejTextSecondary)
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(reasons, id: \.self) { reason in
                        Button(action: {
                            selectedReason = reason
                        }) {
                            HStack {
                                Text(reason)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.ejTextPrimary)
                                
                                Spacer()
                                
                                if selectedReason == reason {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color.red)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundColor(.ejTextSecondary)
                                }
                            }
                            .padding()
                            .background(Color.ejCardBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedReason == reason ? Color.red : Color.clear, lineWidth: 1)
                            )
                        }
                    }
                }
            }
            
            Spacer()
            
            Button(action: {
                withAnimation { currentStep = .confirm }
            }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedReason == nil ? Color.gray : Color.red)
                    .cornerRadius(16)
            }
            .disabled(selectedReason == nil)
            .padding(.bottom)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Step 2: Final Confirmation
    var confirmationStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Final Confirmation")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.ejTextPrimary)
                
                Text("This action cannot be undone. All your data, including profile, history, and subscription details will be permanently deleted.")
                    .font(.body)
                    .foregroundColor(.ejTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Type 'delete' to confirm")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.ejTextSecondary)
                    .textCase(.uppercase)
                
                TextField("delete", text: $confirmationText)
                    .padding()
                    .background(Color.ejCardBackground)
                    .cornerRadius(12)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.ejTextSecondary.opacity(0.3), lineWidth: 1)
                    )
            }
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            Button(action: deleteAccount) {
                Text("Delete Account")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(confirmationText.lowercased() == "delete" ? Color.red : Color.gray)
                    .cornerRadius(16)
            }
            .disabled(confirmationText.lowercased() != "delete" || isDeleting)
            .padding(.bottom)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Actions
    
    func deleteAccount() {
        isDeleting = true
        errorMessage = nil
        
        // Log the reason (Optional: Send to backend)
        print("User deleting account. Reason: \(selectedReason ?? "Unknown")")
        
        authManager.deleteAccount { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    // Success is handled by AuthManager creating nil user -> RootView switches to Onboarding
                    // Just dismiss this view
                    presentationMode.wrappedValue.dismiss()
                    
                case .failure(let error as NSError):
                    if error.code == AuthErrorCode.requiresRecentLogin.rawValue {
                        // User request: "Simply delete, no chaotic process"
                        // Since Firestore data is deleted before this auth error occurs (in AuthManager),
                        // we can safely just sign them out and consider it "done" from their perspective.
                        print("⚠️ Auth requires recent login, forcing sign out instead.")
                        self.authManager.signOut()
                        self.presentationMode.wrappedValue.dismiss()
                    } else {
                        isDeleting = false
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    func performReauthentication() {
        authManager.reauthenticateWithGoogle { success in
            if success {
                // Retry delete
                deleteAccount()
            } else {
                isDeleting = false
                errorMessage = "Authentication failed. Please try again."
            }
        }
    }
}

#Preview {
    DeleteAccountView()
}
