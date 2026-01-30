import SwiftUI
import StoreKit

struct GenderPaywallView: View {
    @Binding var isPresented: Bool
    var onCreditsPurchased: () -> Void
    var onProPurchased: () -> Void
    
    @StateObject private var storeKitManager = StoreKitManager.shared
    @State private var currentPage = 0
    @State private var creditsToBuy = 6
    
    // Calculate price dynamically based on StoreKit product if available
    var creditProduct: Product? {
        storeKitManager.products.first(where: { $0.id == "com.kirtidhwaj.EnglishJi.genderCredit" })
    }
    
    var subscriptionProduct: Product? {
        storeKitManager.products.first(where: { $0.id == "com.kirtidhwaj.EnglishJi.proMonthly" })
    }
    
    var priceDisplay: String {
        guard let product = creditProduct else { return "₹\(Int(Double(creditsToBuy) * 1.5))" }
        // Simple display logic: product.price * quantity (formatted)
        // StoreKit doesn't easily format N * Price string without decimal logic, 
        // so we'll approximate display or rely on typical currency formatting if possible.
        // For Consumable Quantity, StoreKit handles the charge, but we want to show total cost here.
        // Assuming product.price is Decimal.
        let total = product.price * Decimal(creditsToBuy)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = product.priceFormatStyle.locale
        return formatter.string(from: total as NSDecimalNumber) ?? "₹\(Int(Double(creditsToBuy) * 1.5))"
    }

    var body: some View {
        ZStack {
            // Background is page dependent
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header (Page Indicator)
                HStack(spacing: 8) {
                    Circle()
                        .fill(currentPage == 0 ? Color.ejLimeGreen : Color.gray.opacity(0.5))
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(currentPage == 1 ? Color.ejLimeGreen : Color.gray.opacity(0.5))
                        .frame(width: 8, height: 8)
                }
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                // Tab View
                TabView(selection: $currentPage) {
                    // SLIDE 1: Consumable Credits
                    creditsSlide
                        .tag(0)
                        .padding(.horizontal, 24)
                    
                    // SLIDE 2: Pro Subscription
                    subscriptionSlide
                        .tag(1)
                        .padding(.horizontal, 24)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Hide default dots
            }
            .edgesIgnoringSafeArea(.bottom)
            
            // Close Button
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation { isPresented = false }
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                Spacer()
            }
        }
        .task {
            // Important: Fetch products when view appears
            await storeKitManager.fetchProducts()
        }
    }
    
    // MARK: - Slide 1: Credits
    
    private var creditsSlide: some View {
        VStack {
            Spacer()
            
            ZStack {
                Color.ejDarkerGreen
                
                VStack(spacing: 30) {
                    // Big Circular Counter
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.05))
                            .frame(width: 200, height: 200)
                        
                        Text("\(creditsToBuy)")
                            .font(.system(size: 96, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Gender based calls")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                    
                    // Controls
                    HStack(spacing: 30) {
                        Button(action: {
                            if creditsToBuy > 1 { creditsToBuy -= 1 }
                        }) {
                            Image(systemName: "minus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        
                        Button(action: {
                            creditsToBuy += 1
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                    
                    // Price
                    Text(priceDisplay)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 10)
                    
                    // Unlock Button
                    Button(action: {
                        Task {
                            if let product = creditProduct {
                                do {
                                    // Purchase quantity
                                    try await storeKitManager.purchase(product, quantity: creditsToBuy)
                                    // Success
                                    let impact = UIImpactFeedbackGenerator(style: .medium)
                                    impact.impactOccurred()
                                    onCreditsPurchased()
                                    isPresented = false
                                } catch {
                                    print("Purchase failed: \(error)")
                                }
                            } else {
                                // Fallback simulation logic if product fetch fails (dev mode)
                                UserManager.shared.addGenderCredits(creditsToBuy)
                                onCreditsPurchased()
                                isPresented = false
                            }
                        }
                    }) {
                        Text("Unlock now")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.ejLimeGreen)
                            .clipShape(Capsule())
                    }
                }
                .padding(40)
            }
            .clipShape(Rectangle()) // Standardizing to Sharp/Rect
            .cornerRadius(0)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            .frame(height: 600) // Fixed height for consistency
            
            Spacer()
        }
    }
    
    // MARK: - Slide 2: Subscription
    
    private var subscriptionSlide: some View {
        VStack {
            Spacer()
            
            ZStack {
                Color.ejLimeGreen
                
                VStack(spacing: 0) {
                    
                    // Header
                    Text("UNLOCK PRO")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.ejDarkerGreen)
                        .padding(.top, 40)
                        .padding(.bottom, 30)
                    
                    // Features
                    VStack(alignment: .leading, spacing: 20) {
                        featureRow("No ads")
                        featureRow("Advanced vocabs")
                        featureRow("Priority support")
                        featureRow("20 gender based calls/day")
                        featureRow("Unlimited reconnect\nwith last caller")
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                    
                    // Pricing
                    if let product = subscriptionProduct {
                         // Divider
                         Rectangle()
                             .fill(Color.black.opacity(0.1))
                             .frame(height: 1)
                             .padding(.horizontal, 20)
                             .padding(.bottom, 20)

                        Text("\(product.displayPrice)/month")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                            .padding(.bottom, 16)
                        
                        Button(action: {
                            Task {
                                try? await storeKitManager.purchase(product)
                                if storeKitManager.isPro {
                                    onProPurchased()
                                    isPresented = false
                                }
                            }
                        }) {
                            Text("Unlock now")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.ejLimeGreen)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.ejDarkerGreen)
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 40)
                    } else {
                        ProgressView()
                            .padding()
                    }
                    
                    // Terms
                    HStack(spacing: 8) {
                        Text("Safe Payment")
                        Text("No Commitment")
                        Text("Cancel Anytime")
                    }
                    .font(.system(size: 10))
                    .foregroundColor(.ejDarkerGreen.opacity(0.7))
                    .padding(.top, 16)
                    .padding(.bottom, 30)
                }
            }
            .clipShape(Rectangle())
            .cornerRadius(0)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            .frame(height: 600)
            
            Spacer()
        }
    }
    
    private func featureRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.ejDarkerGreen)
                .font(.system(size: 22))
            
            Text(text)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.ejDarkerGreen)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
