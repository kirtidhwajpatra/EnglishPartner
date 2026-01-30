
//
//  EnglishJiApp.swift
//  EnglishJi
//
//  Created by Mr SwiftUI on 06/12/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import GoogleSignIn
import AVFoundation

@main
struct EnglishJiApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .onOpenURL { url in
                    print("[App] Received URL: \(url)")
                    if Auth.auth().canHandle(url) {
                        print("[App] Auth handled URL")
                    } else {
                        _ = GIDSignIn.sharedInstance.handle(url)
                    }
                }
        }
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        FirebaseApp.configure()
        configureGlobalAudioSession()
        
        // 🔥 Connect to backend socket after Firebase auth is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            SocketManager.shared.connect()
        }
        
        application.registerForRemoteNotifications()
        
        return true
    }
    
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        if Auth.auth().canHandle(url) {
            return true
        }
        return GIDSignIn.sharedInstance.handle(url)
    }
    
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable : Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        if Auth.auth().canHandleNotification(userInfo) {
            completionHandler(.noData)
            return
        }
        completionHandler(.newData)
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("[AppDelegate] 🟢 Successfully registered for APNs. Token: \(token.prefix(10))...")
        
        // With Proxy Enabled, we can try .unknown or let Firebase handle it swizzled.
        // Explicitly setting .unknown is safer if we keep this delegate method.
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        print("[AppDelegate] Set APNs token type to UNKNOWN (Auto-Detect)")
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("[AppDelegate] 🔴 Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    private func configureGlobalAudioSession() {
        // Initialize audio session configuration on startup
        // This ensures the app is ready for VoIP or media playback immediately
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetooth, .allowBluetoothA2DP, .duckOthers])
            try session.setActive(true)
        } catch {
            print("[AppDelegate] Failed to configure audio session: \(error)")
        }
    }
}
