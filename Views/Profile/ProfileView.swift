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
            // Background
            Color(red: 0.98, green: 0.98, blue: 0.99).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.ejDarkerGreen)
                            .padding(10)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    
                    Text("My Profile")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.ejDarkerGreen)
                        .padding(.leading, 10)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // User Info Card
                        VStack(spacing: 16) {
                            // Avatar
                            ZStack {
                                Circle()
                                    .fill(Color.ejLimeGreen.opacity(0.2))
                                    .frame(width: 80, height: 80)
                                
                                Text(String(authManager.user?.email?.prefix(1) ?? "U").uppercased())
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.ejDarkerGreen)
                            }
                            
                            VStack(spacing: 4) {
                                Text(authManager.user?.displayName ?? "User")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.ejDarkerGreen)
                                
                                Text(authManager.user?.email ?? "No Email")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 24)
                        
                        // Membership Card
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Membership")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.ejDarkerGreen)
                                
                                Spacer()
                                
                                if authManager.isProMember {
                                    Text("PRO ACTIVE")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.ejDarkerGreen)
                                        .clipShape(Capsule())
                                } else {
                                    Text("FREE LISTENER")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.gray)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.gray.opacity(0.2))
                                        .clipShape(Capsule())
                                }
                            }
                            
                            Divider()
                            
                            if authManager.isProMember {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(.ejDarkerGreen)
                                        Text("Talk Plus Plan")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.black)
                                    }
                                    
                                    if let expiry = storeKitManager.subscriptionExpirationDate {
                                        Text("Renews on \(expiry.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    } else {
                                        Text("Subscription Active")
                                             .font(.system(size: 14))
                                             .foregroundColor(.gray)
                                    }
                                }
                            } else {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Upgrade to unlock unlimited speaking time and priority matching.")
                                        .font(.system(size: 15))
                                        .foregroundColor(.gray)
                                        .fixedSize(horizontal: false, vertical: true)
                                    
                                    Button(action: {
                                        showPaywall = true
                                    }) {
                                        Text("Upgrade to Pro")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(Color.ejDarkerGreen)
                                            .cornerRadius(12)
                                    }
                                }
                            }
                            
                            // Restore Purchase Button
                            Button(action: {
                                restorePurchases()
                            }) {
                                HStack {
                                    if isRestoring {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                    }
                                    Text("Restore Purchases")
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.ejDarkerGreen.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.top, 8)
                            }
                            .disabled(isRestoring)
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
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
