import Foundation
import SocketIO
import FirebaseAuth
import Combine

class SocketManager: ObservableObject {
    static let shared = SocketManager()
    
    // NOTE: You must install 'Socket.IO-Client-Swift' via SPM
    // URL: https://github.com/socketio/socket.io-client-swift
    // Version: 16.0.0 or later
    
    private var manager: SocketIO.SocketManager?
    private var socket: SocketIOClient?
    
    @Published var isOnline: Bool = false
    
    private init() {
        // Setup will be called explicitly
    }
    
    func connect() {
        guard let currentUser = Auth.auth().currentUser else {
            print("❌ Socket: No User logged in")
            return
        }
        
        currentUser.getIDToken { token, error in
            guard let token = token else { 
                print("❌ Failed to get Firebase token: \(error?.localizedDescription ?? "unknown")")
                return 
            }
            
            print("🔑 Got Firebase token, connecting socket...")
            
            // Initialize Manager with auth in URL
            // ⚠️ Ensure AppConfig.backendURL is set to production server for release
            guard let socketURL = URL(string: AppConfig.backendURL) else {
                print("❌ Invalid Socket URL")
                return
            }
            
            self.manager = SocketIO.SocketManager(
                socketURL: socketURL,
                config: [
                    .log(false),
                    .compress,
                    .extraHeaders(["Authorization": "Bearer \(token)"])
                ]
            )
            
            self.socket = self.manager?.defaultSocket
            
            // Set auth after socket creation
            self.socket?.connect(withPayload: ["token": token])
            
            self.setupListeners()
        }
    }
    
    func disconnect() {
        socket?.disconnect()
    }
    
    private func setupListeners() {
        socket?.on(clientEvent: .connect) { data, ack in
            print("✅ Socket Connected")
            DispatchQueue.main.async {
                self.isOnline = true
            }
        }
        
        socket?.on(clientEvent: .disconnect) { data, ack in
            print("🔌 Socket Disconnected")
            DispatchQueue.main.async {
                self.isOnline = false
            }
        }
        
        socket?.on("user:online") { data, ack in
            print("🟢 User Online: \(data)")
            // Notify Discover View to reload via NotificationCenter or Callback
            NotificationCenter.default.post(name: .discoverUpdateNeeded, object: nil)
        }
        
        socket?.on("user:offline") { data, ack in
            print("⚫ User Offline: \(data)")
             NotificationCenter.default.post(name: .discoverUpdateNeeded, object: nil)
        }
        
        socket?.on("discover:update") { data, ack in
            print("✨ Discover Update Signal Received")
            NotificationCenter.default.post(name: .discoverUpdateNeeded, object: nil)
        }
    }
}

extension Notification.Name {
    static let discoverUpdateNeeded = Notification.Name("discoverUpdateNeeded")
}

// Dummy stub if SocketIO is missing to prevent build errors before installation
// Undo this hack after installing the pod/SPM
/*
class SocketManagerSpec {
    var defaultSocket: SocketIOClient?
    init(socketURL: URL, config: Any) {}
}
class SocketIOClient {
    func connect() {}
    func disconnect() {}
    func on(_ event: String, callback: ([Any], Any) -> Void) {}
    func on(clientEvent: SocketClientEvent, callback: ([Any], Any) -> Void) {}
}
enum SocketClientEvent { case connect, disconnect }
typealias SocketIOClientConfiguration = [String: Any]
*/
