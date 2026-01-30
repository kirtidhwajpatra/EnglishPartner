import SwiftUI
import GoogleMobileAds
import Combine

class AdsManager: NSObject, ObservableObject {
    static let shared = AdsManager()
    
    // Production IDs
    let bannerAdUnitID = "ca-app-pub-6825397802928097/7796981268"
    let rewardedAdUnitID = "ca-app-pub-6825397802928097/8434876131"
    let callMRECTAdUnitID = "ca-app-pub-6825397802928097/6791795436"
    
    @Published var rewardedAd: RewardedAd?
    @Published var isAdAvailable = false
    
    override init() {
        super.init()
        // Initialize Ads (call this from App Delegate)
        MobileAds.shared.start(completionHandler: nil)
        loadRewardedAd()
    }
    
    func loadRewardedAd() {
        let request = Request()
        RewardedAd.load(with: rewardedAdUnitID, request: request) { [weak self] ad, error in
            if let error = error {
                print("Failed to load rewarded ad with error: \(error.localizedDescription)")
                return
            }
            
            print("Rewarded ad loaded.")
            self?.rewardedAd = ad
            self?.rewardedAd?.fullScreenContentDelegate = self
            self?.isAdAvailable = true
        }
    }
    
    func showRewardedAd(completion: @escaping () -> Void) {
        guard let ad = rewardedAd, let root = getRootViewController() else {
            print("Ad wasn't ready")
            return
        }
        
        ad.present(from: root) {
            // Reward the user
            print("User earned reward.")
            completion()
        }
    }
    
    // Helper to get root VC
    private func getRootViewController() -> UIViewController? {
        guard let screen = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return nil }
        return screen.windows.first?.rootViewController
    }
}

extension AdsManager: FullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("Ad dismissed.")
        self.rewardedAd = nil
        self.isAdAvailable = false
        // Reload for next time
        loadRewardedAd()
    }
    
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad failed to present: \(error.localizedDescription)")
        self.rewardedAd = nil
        self.isAdAvailable = false
        loadRewardedAd()
    }
}
