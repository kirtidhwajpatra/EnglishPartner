//
//  AuthManager.swift
//  EnglishJi
//
//  Created by Mr SwiftUI on 08/12/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import AuthenticationServices
import Combine

class AuthManager: NSObject, ObservableObject {
    @Published var user: User?
    @Published var isOnboardingCompleted: Bool = false
    @Published var isProMember: Bool = false
    @Published var errorMessage: String = ""
    
    // Singleton instance
    static let shared = AuthManager()
    
    override init() {
        super.init()
        // Listen to auth changes (persists login state)
        Auth.auth().addStateDidChangeListener { _, user in
            self.user = user
        }
    }
    
    // MARK: - Google Sign In
    func signInWithGoogle(completion: @escaping (Bool) -> Void) {
        // 1. Get the root view controller
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            print("Root View Controller not found")
            return
        }
        
        // 2. Start the Google Sign In flow
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] result, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                completion(false)
                return
            }
            
            let accessToken = user.accessToken.tokenString
            
            // 3. Create Firebase Credential
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: accessToken)
            
            // 4. Authenticate with Firebase
            Auth.auth().signIn(with: credential) { res, error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                    return
                }
                completion(true)
            }
        }
    }
    
    // MARK: - Re-authentication
    func reauthenticateWithGoogle(completion: @escaping (Bool) -> Void) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            completion(false)
            return
        }
        
        // Start Google Sign In flow specifically for re-auth
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] result, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                completion(false)
                return
            }
            
            let accessToken = user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
            
            // Re-authenticate Firebase User
            Auth.auth().currentUser?.reauthenticate(with: credential) { result, error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                } else {
                    completion(true)
                }
            }
        }
    }
    
    // MARK: - Sign Out
    func signOut() {
        do {
            try Auth.auth().signOut()
            self.user = nil
            self.isOnboardingCompleted = false
        } catch {
            print("Error signing out")
        }
    }
    
    func completeOnboarding() {
        self.isOnboardingCompleted = true
    }
    
    func upgradeToPro() {
        self.isProMember = true
    }
    
    func downgradeToFree() {
        self.isProMember = false
    }
    
    // MARK: - Account Deletion
    func deleteAccount(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let currentUser = Auth.auth().currentUser else {
            completion(.failure(NSError(domain: "AuthManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])))
            return
        }
        
        let userId = currentUser.uid
        
        // 1. Delete Firestore Data
        Firestore.firestore().collection("users").document(userId).delete { error in
            if let error = error {
                print("⚠️ Failed to delete Firestore profile: \(error.localizedDescription)")
                // Proceeding anyway as Auth deletion is the critical compliance part
            }
            
            // 2. Delete Auth User
            currentUser.delete { error in
                if let error = error {
                    // Re-login might be required if sensitive
                    completion(.failure(error))
                } else {
                    self.user = nil
                    self.isOnboardingCompleted = false
                    self.isProMember = false
                    completion(.success(()))
                }
            }
        }
    }
}
