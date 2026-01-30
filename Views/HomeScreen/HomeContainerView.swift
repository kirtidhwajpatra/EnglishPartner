//
//  HomeContainerView.swift
//  EnglishJi
//
//  Simplified for new flow
//

import SwiftUI
import AVFoundation
import FirebaseAuth

// MARK: - Home Container View
struct HomeContainerView: View {
    @ObservedObject var webRTCManager: WebRTCManager
    @State private var currentPhase: AppPhase = .home

    var body: some View {
        ZStack {
            // Background
            Color.ejBackground.ignoresSafeArea()

            // Main content based on phase
            if currentPhase == .inCall {
                // Call is handled by RootView
                Color.clear
            } else if currentPhase == .textSearching {
                TextSearchingView(onCancel: cancelSearch)
                    .transition(.opacity)
            } else if currentPhase == .inChat {
                ChatView(webRTCManager: webRTCManager, onEndChat: endChat)
                    .transition(.opacity)
            } else {
                // Home and Searching states
                HomeView(
                    webRTCManager: webRTCManager,
                    currentPhase: currentPhase,
                    onConnectTap: startMatchmaking,
                    onTextConnectTap: startTextMatchmaking,
                    onReconnectTap: startReconnectMatchmaking,
                    onCancelTap: cancelSearch
                )
            }
            
            // Call Summary Overlay
            if webRTCManager.showCallSummary {
                CallSummaryView(webRTCManager: webRTCManager)
                    .transition(.move(edge: .bottom))
                    .zIndex(2)
            }
        }
        .onChange(of: webRTCManager.isInCall) { inCall in
            // For text mode, we handle transitions via connectionState to .inChat
            if webRTCManager.currentMatchMode == "text" { return }
            
            withAnimation(.easeInOut(duration: 0.5)) {
                currentPhase = inCall ? .inCall : .home
            }
        }
        .onChange(of: webRTCManager.connectionState) { state in
            withAnimation(.spring()) {
                if state == "Connected" {
                    // Transition based on what we interpreted as the intent
                    if currentPhase == .textSearching {
                        currentPhase = .inChat
                    }
                    // For voice (.searching), we wait for isInCall to flip to true
                    // This prevents showing the white screen during the 2s delay
                } else if state == "Idle" {
                     // Reset if disconnected
                     if currentPhase == .searching || currentPhase == .textSearching || currentPhase == .inChat {
                         currentPhase = .home
                     }
                }
            }
        }
    }
    
    // MARK: - Actions
    
    func startMatchmaking(gender: String? = nil) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentPhase = .searching
        }
        
        let userId = UserManager.shared.currentUserId
        webRTCManager.startMatchmaking(userId: userId, genderPreference: gender)
    }
    
    func startTextMatchmaking() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentPhase = .textSearching
        }
        
        let userId = UserManager.shared.currentUserId
        // Start REAL text matchmaking
        webRTCManager.startMatchmaking(userId: userId, mode: "text")
    }
    
    func startReconnectMatchmaking() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentPhase = .searching
        }
        
        let userId = UserManager.shared.currentUserId
        
        // Pass targetUserId if we have it, otherwise it acts as a normal voice search
        let targetId = webRTCManager.lastCallPartnerId.isEmpty ? nil : webRTCManager.lastCallPartnerId
        
        if targetId == nil {
            print("⚠️ Magic Reconnect: No last partner ID found. Falling back to normal search.")
        } else {
             print("✨ Magic Reconnect: Targeting user \(targetId!)")
        }
        
        webRTCManager.startMatchmaking(userId: userId, mode: "voice", targetUserId: targetId, isReconnectIntent: true)
    }
    
    func cancelSearch() {
        webRTCManager.disconnect()
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentPhase = .home
        }
    }
    
    func endChat() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentPhase = .home
        }
    }
}

#Preview {
    HomeContainerView(webRTCManager: WebRTCManager())
}
