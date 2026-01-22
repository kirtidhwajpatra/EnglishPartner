import Foundation
import FirebaseAuth

class APIService {
    static let shared = APIService()
    
    // Use localhost for Simulator, or IP for device.
    // Simulator usually maps localhost to Mac's localhost.
    private let baseURL = "http://localhost:3000/api"
    
    private init() {}
    
    // MARK: - Generic Request
    private func performRequest<T: Decodable>(endpoint: String, method: String, body: Any? = nil, completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Auth Header
        if let token = Auth.auth().currentUser?.getIDTokenResult(completion: { result, _ in
            // This is async, but for simplicity in this MVP we might need to handle token fetching better.
            // For now, let's assume valid session or fetch synchronously-ish via a helper if needed.
            // But wait, getIDToken is async.
        }) {
             // Handling async token fetch inside a sync request builder is tricky.
             // Let's wrap the whole thing.
        }
        
        // Proper Async Token Fetch
        Auth.auth().currentUser?.getIDToken(completion: { token, error in
            if let error = error {
                print("❌ Auth Token Error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            if let token = token {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
            
            if let body = body {
                do {
                    request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
                } catch {
                    completion(.failure(error))
                    return
                }
            }
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let data = data else {
                    completion(.failure(NSError(domain: "No Data", code: 0)))
                    return
                }
                
                // Debug Print
                if let str = String(data: data, encoding: .utf8) {
                    print("📡 API Response [\(method) \(endpoint)]: \(str)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(T.self, from: data)
                    completion(.success(decoded))
                } catch {
                    completion(.failure(error))
                }
            }.resume()
        })
    }
    
    // MARK: - Users
    
    func createUser(name: String, username: String, completion: @escaping (Result<UserBackendModel, Error>) -> Void) {
        let body: [String: Any] = [
            "name": name,
            "username": username
        ]
        performRequest(endpoint: "/users", method: "POST", body: body, completion: completion)
    }
    
    func getMyProfile(completion: @escaping (Result<UserBackendModel, Error>) -> Void) {
        performRequest(endpoint: "/users/me", method: "GET", completion: completion)
    }
    
    func updateProfile(data: [String: Any], completion: @escaping (Result<UserBackendModel, Error>) -> Void) {
        performRequest(endpoint: "/users/me", method: "PATCH", body: data, completion: completion)
    }
    
    func getDiscoverUsers(page: Int = 1, completion: @escaping (Result<DiscoverResponse, Error>) -> Void) {
        performRequest(endpoint: "/users/discover?page=\(page)", method: "GET", completion: completion)
    }
}

// MARK: - Models

struct UserBackendModel: Codable, Identifiable {
    let id: String
    let firebase_uid: String
    let name: String
    let username: String
    let bio: String?
    let profile_image_url: String?
    let is_online: Bool?
    let interests: [String]?
    let language_level: String?
}

struct DiscoverResponse: Codable {
    let data: [UserBackendModel]
    let meta: MetaData
}

struct MetaData: Codable {
    let page: Int
    let limit: Int
    let count: Int
}
