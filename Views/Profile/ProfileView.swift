import SwiftUI
import StoreKit
import FirebaseAuth

struct ProfileView: View {
    @ObservedObject var authManager = AuthManager.shared
    @ObservedObject var storeKitManager = StoreKitManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showPaywall = false
    @State private var isRestoring = false
    @State private var restoreMessage = ""
    @State private var showRestoreAlert = false
    
    var body: some View {
        ZStack {
            // Background - Soft light gray
            Color(red: 0.97, green: 0.97, blue: 0.98).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "06624A")) // ejDarkerGreen
                            .padding(12)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    
                    Text("My Profile")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "06624A"))
                        .padding(.leading, 12)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                ScrollView {
                    VStack(spacing: 20) { // Tighter spacing between cards
                        // User Info Card
                        VStack(spacing: 16) {
                            // Avatar
                            ZStack {
                                Circle()
                                    // Custom pale lime matching reference
                                    .fill(Color(red: 0.95, green: 0.98, blue: 0.85))
                                    .frame(width: 100, height: 100) // Larger
                                
                                Text(String(authManager.user?.email?.prefix(1) ?? "U").uppercased())
                                    .font(.system(size: 40, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(hex: "06624A"))
                            }
                            
                            VStack(spacing: 4) {
                                Text(authManager.user?.displayName ?? "User")
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "06624A"))
                                
                                Text(authManager.user?.email ?? "No Email")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.04), radius: 15, x: 0, y: 5)
                        .padding(.horizontal, 24)
                        
                        // Membership Card
                        VStack(alignment: .leading, spacing: 0) {
                            // Header Row
                            HStack {
                                Text("Membership")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "06624A"))
                                
                                Spacer()
                                
                                if authManager.isProMember {
                                    Text("PRO ACTIVE")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color(hex: "06624A"))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color(hex: "BDE00E")) // Main Lime
                                        .clipShape(Capsule())
                                } else {
                                    Text("FREE LISTENER")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color.gray.opacity(0.8))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color(white: 0.9))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(24)
                            
                            Divider().opacity(0.6)
                            
                            // Content
                            VStack(alignment: .leading, spacing: 16) {
                                if authManager.isProMember {
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundColor(Color(hex: "06624A"))
                                            Text("Talk Plus Plan")
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.black)
                                        }
                                        
                                        if let expiry = storeKitManager.subscriptionExpirationDate {
                                            Text("Renews on \(expiry.formatted(date: .abbreviated, time: .omitted))")
                                                .font(.system(size: 14))
                                                .foregroundColor(.gray)
                                        }
                                    }
                                } else {
                                    Text("Upgrade to unlock unlimited speaking time and priority matching.")
                                        .font(.system(size: 15))
                                        .foregroundColor(.gray)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .padding(.top, 8)
                                    
                                    Button(action: {
                                        showPaywall = true
                                    }) {
                                        Text("Upgrade to Pro")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14) // Taller button
                                            .background(Color(hex: "06624A"))
                                            .cornerRadius(12)
                                    }
                                }
                                
                                // Restore Purchase Button (Always visible logic if not pro, or always?)
                                // Reference shows it at bottom
                                Button(action: {
                                    restorePurchases()
                                }) {
                                    Text("Restore Purchases")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(Color(hex: "06624A").opacity(0.8))
                                        .frame(maxWidth: .infinity)
                                }
                                .padding(.top, 4)
                            }
                            .padding(24)
                        }
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.04), radius: 15, x: 0, y: 5)
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            ProPaywallView(isPresented: $showPaywall, onUpgrade: {
                // Maybe show a success confetti?
                // AuthManager is already updated by paywall logic
            })
        }
        .alert("Restore", isPresented: $showRestoreAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(restoreMessage)
        }
    }
    
    private func restorePurchases() {
        isRestoring = true
        Task {
            // Force sync with App Store
            try? await AppStore.sync()
            await storeKitManager.updateCustomerProductStatus()
            
            DispatchQueue.main.async {
                isRestoring = false
                if authManager.isProMember {
                    restoreMessage = "Purchases restored successfully. You are a Pro member!"
                } else {
                    restoreMessage = "No active subscriptions found."
                }
                showRestoreAlert = true
            }
        }
    }
}

#Preview {
    ProfileView()
}
