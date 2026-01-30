import Foundation
import Combine
import StoreKit
import SwiftUI

class StoreKitManager: ObservableObject {
    static let shared = StoreKitManager()
    
    @Published var products: [Product] = []
    @Published var isPro: Bool = false
    @Published var subscriptionGroupStatus: Product.SubscriptionInfo.Status?
    
    // Product IDs
    private let productDict: [String: String] = [
        "com.kirtidhwaj.EnglishJi.proMonthly": "Talk Plus",
        "com.kirtidhwaj.EnglishJi.genderCredit": "Gender Call Credit"
    ]
    
    @Published var subscriptionExpirationDate: Date?
    
    init() {
        // Check current status on launch
        Task {
            await updateCustomerProductStatus()
        }
        
        // Listen for transaction updates
        Task {
            for await result in Transaction.updates {
                switch result {
                case .verified(let transaction):
                    await transaction.finish()
                    await updateCustomerProductStatus()
                case .unverified:
                    break
                }
            }
        }
    }
    
    @MainActor
    func fetchProducts() async {
        do {
            let products = try await Product.products(for: productDict.keys)
            self.products = products
        } catch {
            print("Failed to fetch products: \(error)")
        }
    }
    
    @MainActor
    func purchase(_ product: Product, quantity: Int = 1) async throws {
        let options: Set<Product.PurchaseOption> = [.quantity(quantity)]
        let result = try await product.purchase(options: options)
        
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await transaction.finish()
                
                // If it's a consumable credit, add credits immediately
                if transaction.productID == "com.kirtidhwaj.EnglishJi.genderCredit" {
                    let purchasedQuantity = transaction.purchasedQuantity
                    UserManager.shared.addGenderCredits(purchasedQuantity)
                }
                
                // Still update subscription status
                await updateCustomerProductStatus()
                
            case .unverified:
                break
            }
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }
    
    @MainActor
    func updateCustomerProductStatus() async {
        var hasActivePro = false
        var expiration: Date? = nil
        
        // Check for valid subscriptions in entitlements
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if productDict.keys.contains(transaction.productID) {
                    // Check if valid (not expired)
                    // Note: currentEntitlements usually only returns valid ones, but checking expiration is safe
                    if let expDate = transaction.expirationDate {
                        if expDate > Date() {
                            hasActivePro = true
                            expiration = expDate
                        }
                    } else {
                        // No expiration date (e.g. lifetime), assume valid
                        hasActivePro = true
                    }
                }
            }
        }
        
        self.isPro = hasActivePro
        self.subscriptionExpirationDate = expiration
        
        if hasActivePro {
            AuthManager.shared.upgradeToPro()
        } else {
            AuthManager.shared.downgradeToFree()
        }
    }
    

}
