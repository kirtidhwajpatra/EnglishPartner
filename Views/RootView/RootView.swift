import SwiftUI

struct RootView: View {
    @StateObject private var authManager = AuthManager.shared
    @StateObject private var webRTCManager = WebRTCManager()
    
    // Call state
    @State private var callDurationSeconds = 0
    @State private var callTimer: Timer?
    
    var body: some View {
        Group {
            if authManager.user != nil || authManager.isOnboardingCompleted {
                // User is logged in - Show main app
                ZStack {
                    // Main Home View
                    HomeContainerView(webRTCManager: webRTCManager)
                        .transition(AnyTransition.move(edge: .trailing))
                    
                    // Full Screen Call Overlay (Only for Voice)
                    if webRTCManager.isInCall && webRTCManager.currentMatchMode == "voice" {
                        CallInProgressView(
                            webRTCManager: webRTCManager,
                            callDuration: formattedDuration,
                            onMinimize: {
                                // No minimize in simplified flow
                            },
                            onEndCall: {
                                endCall()
                            }
                        )
                        .transition(.move(edge: .bottom))
                        .zIndex(99)
                    }
                }
                .environmentObject(webRTCManager)
                .onChange(of: webRTCManager.isInCall) { isInCall in
                    if isInCall {
                        startTimer()
                    } else {
                        endCall()
                    }
                }
                
            } else {
                // User is NOT logged in - Show onboarding
                OnboardingContainerView()
                    .transition(AnyTransition.move(edge: .leading))
            }
        }
        .animation(.easeInOut, value: authManager.user)
    }
    
    // MARK: - Call Timer Logic
    
    private var formattedDuration: String {
        let m = callDurationSeconds / 60
        let s = callDurationSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    func startTimer() {
        callDurationSeconds = 0
        callTimer?.invalidate()
        callTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            callDurationSeconds += 1
        }
    }
    
    func endCall() {
        callTimer?.invalidate()
        callTimer = nil
        callDurationSeconds = 0
        
        if webRTCManager.isInCall {
            webRTCManager.disconnect()
        }
    }
}
