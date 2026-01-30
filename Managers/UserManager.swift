import Foundation
import Combine
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct UserProfile: Codable, Identifiable {
    var id: String?
    var displayName: String
    var age: Int
    var gender: String // "male", "female", "other"
    var phoneNumber: String
    var profilePictureURL: String?
    var isPro: Bool = false
    var genderCallCredits: Int = 0 // Track consumable credits
    var blockedUsers: [String] = [] // List of blocked user IDs
    var createdAt: Date = Date()
}

class UserManager: ObservableObject {
    static let shared = UserManager()
    
    @Published var currentUserProfile: UserProfile?
    private let db = Firestore.firestore()
    
    // 🔥 CENTRALIZED USER ID LOGIC
    // Ensures WebRTC (Call) and Chat (List/Detail) ALWAYS use the same ID.
    var currentUserId: String {
        // 1. If Real Firebase Auth exists, use it.
        if let authId = Auth.auth().currentUser?.uid {
            return authId
        }
        
        // 2. Otherwise, use Persistent Simulator/Guest ID from UserDefaults
        // 🔥 RESETTING IDENTITY TO v3 to clear legacy 'user_gen' IDs
        let key = "current_user_id_v3"
        if let stored = UserDefaults.standard.string(forKey: key) {
            return stored
        }
        
        // 3. Generate New Persistent ID
        #if targetEnvironment(simulator)
        let newId = "user_simulator_\(Int.random(in: 1000...9999))"
        #else
        let newId = "user_iphone_\(Int.random(in: 1000...9999))"
        #endif
        
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }
    
    // MARK: - Firestore Sync
    
    func fetchUserProfile() {
        let userId = currentUserId
        let docRef = db.collection("users").document(userId)
        
        docRef.getDocument { [weak self] document, error in
            if let document = document, document.exists, let data = document.data() {
                // Manual Decoding
                let profile = UserProfile(
                    id: userId,
                    displayName: data["displayName"] as? String ?? "",
                    age: data["age"] as? Int ?? 18,
                    gender: data["gender"] as? String ?? "other",
                    phoneNumber: data["phoneNumber"] as? String ?? "",
                    profilePictureURL: data["profilePictureURL"] as? String,
                    isPro: data["isPro"] as? Bool ?? false,
                    genderCallCredits: data["genderCallCredits"] as? Int ?? 0,
                    blockedUsers: data["blockedUsers"] as? [String] ?? []
                )
                self?.currentUserProfile = profile
                print("✅ Fetched user profile for \(userId)")
            } else {
                print("⚠️ No profile found for \(userId), creating and saving default")
                // Fallback or create new
                let newProfile = UserProfile(
                    id: userId,
                    displayName: Auth.auth().currentUser?.displayName ?? "Guest",
                    age: 18,
                    gender: "other",
                    phoneNumber: ""
                )
                self?.currentUserProfile = newProfile
                // 🔥 CRITICAL FIX: Save immediately so 'updateData' calls (like block/credits) don't fail later
                self?.saveUserProfile(newProfile)
            }
        }
    }
    
    func saveUserProfile(_ profile: UserProfile) {
        let userId = currentUserId
        
        // Manual Encoding to Dictionary
        let data: [String: Any] = [
            "displayName": profile.displayName,
            "age": profile.age,
            "gender": profile.gender,
            "phoneNumber": profile.phoneNumber,
            "profilePictureURL": profile.profilePictureURL ?? NSNull(),
            "isPro": profile.isPro,
            "genderCallCredits": profile.genderCallCredits,
            "blockedUsers": profile.blockedUsers,
            "createdAt": Timestamp(date: profile.createdAt)
        ]
        
        db.collection("users").document(userId).setData(data, merge: true) { error in
            if let error = error {
                print("❌ Error saving user profile: \(error)")
            } else {
                self.currentUserProfile = profile
                print("✅ User profile saved to Firestore for \(userId)")
            }
        }
    }
    
    func updateProfileField(field: String, value: Any) {
        let userId = currentUserId
        db.collection("users").document(userId).setData([field: value], merge: true) { error in
            if let error = error {
                print("❌ Error updating \(field): \(error)")
            } else {
                print("✅ Updated \(field) successfully")
            }
        }
    }
    
    // MARK: - Safety & Reporting
    
    func blockUser(blockedUserId: String) {
        guard var profile = currentUserProfile, let myId = profile.id else { return }
        
        // Add to local list
        if !profile.blockedUsers.contains(blockedUserId) {
            profile.blockedUsers.append(blockedUserId)
            self.currentUserProfile = profile
            
            // Sync to Firestore using setData(merge: true) which is safer than updateData
            db.collection("users").document(myId).setData([
                "blockedUsers": FieldValue.arrayUnion([blockedUserId])
            ], merge: true) { error in
                if let error = error {
                    print("❌ Failed to block user: \(error)")
                } else {
                    print("✅ User \(blockedUserId) blocked")
                }
            }
        }
    }
    
    func reportUser(reportedUserId: String, reason: String) {
        let reportId = UUID().uuidString
        let data: [String: Any] = [
            "reporterId": currentUserId,
            "reportedUserId": reportedUserId,
            "reason": reason,
            "timestamp": FieldValue.serverTimestamp(),
            "status": "pending"
        ]
        
        db.collection("reports").document(reportId).setData(data) { error in
            if let error = error {
                print("❌ Failed to submit report: \(error)")
            } else {
                print("✅ Abuse report submitted for \(reportedUserId)")
            }
        }
    }
    
    // MARK: - Credit Management
    
    func decreaseGenderCredit() {
        guard var profile = currentUserProfile, let myId = profile.id else { return }
        
        if profile.genderCallCredits > 0 {
            profile.genderCallCredits -= 1
            self.currentUserProfile = profile // Local update
            
            db.collection("users").document(myId).updateData([
                "genderCallCredits": FieldValue.increment(Int64(-1))
            ])
        }
    }
    
    func addGenderCredits(_ amount: Int) {
        guard var profile = currentUserProfile, let myId = profile.id else { return }
        
        profile.genderCallCredits += amount
        self.currentUserProfile = profile // Local update
        
        db.collection("users").document(myId).updateData([
            "genderCallCredits": FieldValue.increment(Int64(amount))
        ])
    }
}
