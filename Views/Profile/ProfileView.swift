import SwiftUI
import StoreKit
import FirebaseAuth

struct ProfileView: View {
    @ObservedObject var authManager = AuthManager.shared
    @ObservedObject var storeKitManager = StoreKitManager.shared
    @ObservedObject var userManager = UserManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showPaywall = false
    @State private var showEditProfile = false
    @State private var isRestoring = false
    @State private var restoreMessage = ""
    @State private var showRestoreAlert = false
    @State private var showDeleteAccountSheet = false
    
    var body: some View {
        ZStack {
            // Background - Adaptive
            Color.ejBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Header
                HStack {
                    EJButton(icon: "arrow.left", variant: .back) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    Spacer()
                    
                    Text("PROFILE")
                        .font(DesignSystem.font(.headline))
                        .kerning(2) // Premium spacing
                        .foregroundColor(.ejTextPrimary)
                    
                    Spacer()
                    
                    // Edit Button
                    EJButton("EDIT", variant: .glass()) {
                        showEditProfile = true
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 32) { // Spacious vertical rhythm
                        
                        // MARK: - User Info Card
                        HStack(spacing: 20) {
                            // Sharp Square Avatar
                            ZStack {
                                Rectangle()
                                    .fill(Color.ejLightGreen.opacity(0.2))
                                    .frame(width: 80, height: 80)
                                
                                Text(String(authManager.user?.email?.prefix(1) ?? "U").uppercased())
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(Color.ejDarkerGreen)
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text(userManager.currentUserProfile?.displayName ?? authManager.user?.displayName ?? "Guest User")
                                    .font(.system(size: 24, weight: .heavy))
                                    .foregroundColor(.ejTextPrimary)
                                
                                Text(authManager.user?.email ?? userManager.currentUserProfile?.phoneNumber ?? "No Email")
                                    .font(.system(size: 14))
                                    .foregroundColor(.ejTextSecondary)
                                
                                if let profile = userManager.currentUserProfile {
                                    Text("\(profile.age) • \(profile.gender.capitalized)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(Color.ejAccent)
                                        .padding(.top, 2)
                                }
                            }
                            Spacer()
                        }
                        .padding(20)
                        .background(Color.ejCardBackground)
                        // Sharp corners
                        .clipShape(Rectangle())
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 24)
                        
                        // MARK: - Membership Stats
                        VStack(spacing: 0) {
                            // Header
                            HStack {
                                Text("MEMBERSHIP STATUS")
                                    .font(.system(size: 13, weight: .bold))
                                    .kerning(1.5)
                                    .foregroundColor(.ejTextSecondary)
                                
                                Spacer()
                                
                                if authManager.isProMember {
                                    Text("PRO ACTIVE")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color.ejDarkerGreen)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.ejLightGreen)
                                        .clipShape(Rectangle())
                                } else {
                                    Text("FREE LISTENER")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.gray)
                                        .clipShape(Rectangle())
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 16)
                            
                            // Card content
                            VStack(alignment: .leading, spacing: 20) {
                                if authManager.isProMember {
                                    HStack {
                                        Image(systemName: "star.fill")
                                            .foregroundColor(Color.ejAccent)
                                        Text("Talk Plus Plan Active")
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(.ejTextPrimary)
                                    }
                                    
                                    if let expiry = storeKitManager.subscriptionExpirationDate {
                                        Text("Renews on \(expiry.formatted(date: .long, time: .omitted))")
                                            .font(.system(size: 14))
                                            .foregroundColor(.ejTextSecondary)
                                    }
                                } else {
                                    Text("Upgrade to unlock unlimited speaking time, priority matching, and exclusive learning tools.")
                                        .font(.system(size: 15))
                                        .foregroundColor(.ejTextSecondary)
                                        .multilineTextAlignment(.leading)
                                        .lineSpacing(4)
                                    
                                    Button(action: {
                                        showPaywall = true
                                    }) {
                                        HStack {
                                            Text("UPGRADE TO PRO")
                                            Image(systemName: "arrow.right")
                                        }
                                        .font(.system(size: 14, weight: .bold))
                                        .kerning(1)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color.ejDarkerGreen)
                                        .clipShape(Rectangle()) // Sharp button
                                    }
                                }
                                
                                // Restore Buttons
                                Button(action: {
                                    restorePurchases()
                                }) {
                                    Text("Restore Purchases")
                                        .font(.system(size: 14, weight: .medium))
                                        .underline()
                                        .foregroundColor(.ejTextSecondary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding(.top, 8)
                            }
                            .padding(24)
                            .background(Color.ejCardBackground)
                            .clipShape(Rectangle())
                            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 24)
                        }
                        
                        // MARK: - Actions List
                        VStack(spacing: 2) { // 2px gap for separator look
                            
                            // Links
                            LinkButton(title: "Terms of Service", url: AppConfig.termsURL)
                            LinkButton(title: "Privacy Policy", url: AppConfig.privacyPolicyURL)
                            
                            // Sign Out
                            Button(action: {
                                authManager.signOut()
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                HStack {
                                    Text("Sign Out")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.ejTextPrimary)
                                    Spacer()
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .foregroundColor(.ejTextSecondary)
                                }
                                .padding(20)
                                .background(Color.ejCardBackground)
                            }
                            
                            // Delete
                            Button(action: {
                                showDeleteAccountSheet = true
                            }) {
                                HStack {
                                    Text("Delete Account")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.red)
                                    Spacer()
                                    Image(systemName: "trash")
                                        .foregroundColor(.red.opacity(0.7))
                                }
                                .padding(20)
                                .background(Color.ejCardBackground)
                            }
                        }
                        .background(Color.ejBackground) // Shows through gaps
                        .clipShape(Rectangle())
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showDeleteAccountSheet) {
            DeleteAccountView()
        }
        .fullScreenCover(isPresented: $showPaywall) {
            GenderPaywallView(isPresented: $showPaywall, onCreditsPurchased: {
                // Just refreshing profile if needed, though manager handles it
                userManager.fetchUserProfile()
            }, onProPurchased: {
                authManager.upgradeToPro()
            })
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView()
        }
        .alert("Restore", isPresented: $showRestoreAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(restoreMessage)
        }
        .onAppear {
            userManager.fetchUserProfile()
        }
    }
    
    private func restorePurchases() {
        isRestoring = true
        Task {
            try? await AppStore.sync()
            await storeKitManager.updateCustomerProductStatus()
            DispatchQueue.main.async {
                isRestoring = false
                if authManager.isProMember {
                    restoreMessage = "Purchases restored successfully."
                } else {
                    restoreMessage = "No active subscriptions found."
                }
                showRestoreAlert = true
            }
        }
    }
}

// Helper view for consistent link rows
struct LinkButton: View {
    let title: String
    let url: String
    
    var body: some View {
        Link(destination: URL(string: url)!) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.ejTextPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12))
                    .foregroundColor(.ejTextSecondary)
            }
            .padding(20)
            .background(Color.ejCardBackground)
        }
    }
}

#Preview {
    ProfileView()
}
