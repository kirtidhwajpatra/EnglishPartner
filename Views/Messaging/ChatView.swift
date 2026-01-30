import SwiftUI

struct ChatView: View {
    @ObservedObject var webRTCManager: WebRTCManager
    let onEndChat: () -> Void
    
    @State private var messageText = ""
    @State private var messages: [ChatMessage] = [] // Start empty
    
    // Safety States
    @State private var showBlockAlert = false
    @State private var showReportSheet = false
    @State private var reportReason = ""
    @State private var showReportSuccessAlert = false
    
    var body: some View {
        ZStack {
            Color.ejBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Anonymous Chatter")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.ejTextPrimary)
                        Text("Online")
                            .font(.caption)
                            .foregroundColor(.ejLimeGreen)
                    }
                    
                    Spacer()
                    
                    // Safety Menu
                    Menu {
                        Button(role: .destructive) {
                            showBlockAlert = true
                        } label: {
                            Label("Block User", systemImage: "hand.raised.fill")
                        }
                        
                        Button {
                            showReportSheet = true
                        } label: {
                            Label("Report User", systemImage: "exclamationmark.bubble.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                            .padding(.trailing, 8)
                    }
                    
                    Button(action: {
                        webRTCManager.disconnect()
                        onEndChat()
                    }) {
                        Text("End Chat")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color.ejCardBackground)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 5)
                .zIndex(1)
                
                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input Area
                HStack(spacing: 12) {
                    TextField("Type a message...", text: $messageText)
                        .padding(12)
                        .background(Color.ejSecondaryBackground)
                        .cornerRadius(20)
                    
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.ejDarkerGreen)
                            .padding(10)
                            .background(Color.ejLimeGreen)
                            .clipShape(Circle())
                    }
                    .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
                .background(Color.ejCardBackground)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: -5)
            }
        }
        // Listen for incoming messages
        .onChange(of: webRTCManager.incomingMessage) { newMessage in
            if let msg = newMessage {
                withAnimation {
                    messages.append(msg)
                }
            }
        }
        .alert("Block User", isPresented: $showBlockAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Block", role: .destructive) {
                let partnerId = webRTCManager.lastCallPartnerId
                if !partnerId.isEmpty {
                    UserManager.shared.blockUser(blockedUserId: partnerId)
                    webRTCManager.disconnect()
                    onEndChat()
                }
            }
        } message: {
            Text("Are you sure? You won't meet this user again.")
        }
        .sheet(isPresented: $showReportSheet) {
            VStack(spacing: 20) {
                Text("Report User")
                    .font(.headline)
                    .padding(.top)
                
                TextField("Reason for reporting...", text: $reportReason)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Button("Submit Report") {
                    let partnerId = webRTCManager.lastCallPartnerId
                    if !partnerId.isEmpty {
                        UserManager.shared.reportUser(reportedUserId: partnerId, reason: reportReason)
                        showReportSheet = false
                        showReportSuccessAlert = true
                        reportReason = ""
                    }
                }
                .disabled(reportReason.isEmpty)
                .buttonStyle(.borderedProminent)
                
                Spacer()
            }
            .padding()
            .presentationDetents([.medium])
        }
        .alert("Report Sent", isPresented: $showReportSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Thank you for keeping our community safe. We will review this user.")
        }
    }
    
    func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        // 1. Send via WebRTC
        webRTCManager.sendText(messageText)
        
        // 2. Add to local UI
        let newMessage = ChatMessage(id: UUID(), text: messageText, isUser: true, timestamp: Date())
        withAnimation {
            messages.append(newMessage)
        }
        messageText = ""
    }
}

struct ChatMessage: Identifiable, Equatable {
    let id: UUID
    let text: String
    let isUser: Bool
    let timestamp: Date
}

struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser { Spacer() }
            
            Text(message.text)
                .padding(12)
                .background(message.isUser ? Color.ejDarkerGreen : Color.ejSecondaryBackground)
                .foregroundColor(message.isUser ? .white : .ejTextPrimary)
                .cornerRadius(16)
                .frame(maxWidth: 250, alignment: message.isUser ? .trailing : .leading)
            
            if !message.isUser { Spacer() }
        }
    }
}
