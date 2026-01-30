import Foundation

struct AppConfig {
    // ⚠️ TODO: Replace with your production server URL before App Store submission
    // Example: "https://englishji-backend.onrender.com"
    static let backendURL = "http://localhost:3000" 
    
    // Feature Flags
    static let isProduction = false
    
    // Legal URLs
    static let termsURL = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
    static let privacyPolicyURL = "https://www.freeprivacypolicy.com/live/placeholder" // Replace with your generated policy
}
