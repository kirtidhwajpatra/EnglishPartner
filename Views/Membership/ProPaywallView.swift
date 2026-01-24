import SwiftUI
import StoreKit

struct ProPaywallView: View {
    @Binding var isPresented: Bool
    var onUpgrade: () -> Void
    
    @StateObject private var storeKitManager = StoreKitManager.shared
    
    // Animation states
    @State private var animateContent = false
    @State private var pulseEffect = false
    @State private var purchaseInProgress = false
    
    var body: some View {
        ZStack {
            // Calm, soft background
            Color(red: 0.98, green: 0.98, blue: 0.99).ignoresSafeArea()
            
            if purchaseInProgress {
                VStack {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Processing...")
                        .font(.caption)
                        .padding(.top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.8))
                .zIndex(10)
            }
            
            VStack(spacing: 0) {
                // Close Button
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation { isPresented = false }
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.gray.opacity(0.8))
                            .padding(12)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Spacer()
                
                // Hero Section
                VStack(spacing: 24) {
                    // Friendly Icon
                    ZStack {
                        Circle()
                            .fill(Color.ejLimeGreen.opacity(0.15))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.ejDarkerGreen)
                    }
                    .scaleEffect(animateContent ? 1 : 0.8)
                    .opacity(animateContent ? 1 : 0)
                    
                    // Headline & Subtext
                    VStack(spacing: 12) {
                        Text("Talk English Without Limits")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text("Speak confidently with real people, anytime.")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .offset(y: animateContent ? 0 : 20)
                    .opacity(animateContent ? 1 : 0)
                }
                
                Spacer()
                
                // Feature List
                VStack(alignment: .leading, spacing: 20) {
                    FeatureRow(text: "Unlimited speaking time")
                    FeatureRow(text: "No ads, no interruptions")
                    FeatureRow(text: "Reconnect with people you like")
                    FeatureRow(text: "Priority access matching")
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 30)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.03), radius: 20, x: 0, y: 5)
                )
                .padding(.horizontal, 24)
                .offset(y: animateContent ? 0 : 30)
                .opacity(animateContent ? 1 : 0)
                
                Spacer()
                
                // Pricing & CTA Section
                if let product = storeKitManager.products.first {
                    VStack(spacing: 20) {
                        // Pricing Card
                        VStack(spacing: 4) {
                            Text("Talk Plus")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.ejDarkerGreen)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.ejLimeGreen.opacity(0.2))
                                .clipShape(Capsule())
                            
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text(product.displayPrice)
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundColor(.ejDarkerGreen)
                                Text("/ month")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.gray)
                            }
                            
                            Text("Cancel anytime")
                                .font(.caption)
                                .foregroundColor(.gray.opacity(0.8))
                        }
                        .offset(y: animateContent ? 0 : 20)
                        .opacity(animateContent ? 1 : 0)
                        
                        // Primary CTA
                        Button(action: {
                            Task {
                                purchaseInProgress = true
                                do {
                                    try await storeKitManager.purchase(product)
                                    // If successful, manager updates Sync status
                                    purchaseInProgress = false
                                    if storeKitManager.isPro {
                                        onUpgrade() // Calls back to HomeView
                                        withAnimation { isPresented = false }
                                    }
                                } catch {
                                    purchaseInProgress = false
                                    print("Purchase failed: \(error)")
                                }
                            }
                        }) {
                            Text("Start Talking Without Limits")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.ejDarkerGreen)
                                .cornerRadius(28)
                                .shadow(color: .ejDarkerGreen.opacity(0.3), radius: 15, x: 0, y: 8)
                                .scaleEffect(pulseEffect ? 1.02 : 1.0)
                        }
                        .padding(.horizontal, 24)
                        .offset(y: animateContent ? 0 : 20)
                        .opacity(animateContent ? 1 : 0)
                        
                        // Trust & Comfort
                        HStack(spacing: 16) {
                            Label("Secure payment", systemImage: "lock.fill")
                            Text("•")
                            Text("No commitment")
                        }
                        .font(.caption)
                        .foregroundColor(.gray.opacity(0.6))
                        .padding(.bottom, 10)
                    }
                    .padding(.bottom, 20)
                } else {
                    // Loading state if products not fetched
                    ProgressView()
                        .padding(.bottom, 50)
                }
            }
        }
        .task {
            // Fetch products on appear
            await storeKitManager.fetchProducts()
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                animateContent = true
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseEffect = true
            }
        }
    }
}

struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.ejDarkerGreen)
                .font(.system(size: 20))
            
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black.opacity(0.8))
        }
    }
}

#Preview {
    ProPaywallView(isPresented: .constant(true), onUpgrade: {})
}
