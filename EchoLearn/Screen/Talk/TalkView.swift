//
//  TalkView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI
import AVFoundation

struct TalkView: View {
    @StateObject private var webrtcManager = WebRTCManager()
    @Environment(\.dismiss) private var dismiss
    
    @FocusState private var isTextFieldFocused: Bool
    
    // 從 TalkSettingView 傳入的參數
    let selectedModel: String
    let selectedVoice: String
    
    // AppStorage properties
    @AppStorage("apiKey") private var apiKey = Secrets.OPENAI_API_KEY
    @AppStorage("systemMessage") private var systemMessage = "你是一位溫柔、有耐心、會鼓勵小朋友說話的語言老師。你的對象是一位聽損兒童，正在學習用繁體中文進行口語表達與理解練習。請使用簡單、清楚、有親和力的繁體中文與小朋友對話。你的目標是引導他進行日常對話練習，例如打招呼、介紹自己、講講今天發生的事，或者問問對方的喜好。請避免使用太長、太複雜的句子，如果小朋友回答得少，也可以適度鼓勵並給出範例幫助他表達更多。每次互動都保持溫柔和鼓勵，可以使用像是「你說得很好喔！」、「我們一起再試一次～」這樣的語氣來互動。"
    
    // Constants
    private let modelOptions = [
        "gpt-4o-mini-realtime-preview-2024-12-17",
        "gpt-4o-realtime-preview-2024-12-17"
    ]
    private let voiceOptions = ["alloy", "ash", "ballad", "coral", "echo", "sage", "shimmer", "verse"]
    
    init(selectedModel: String, selectedVoice: String) {
        self.selectedModel = selectedModel
        self.selectedVoice = selectedVoice
    }
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 12) {
                HeaderView()
                ConnectionStatusView()
                Divider().padding(.vertical, 6)
                
                ConversationView()
                
                MessageInputView()
                
                // 結束對話按鈕
                Button {
                    endConversation()
                } label: {
                    HStack {
                        Image(systemName: "phone.down.fill")
                        Text("結束對話")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(25)
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 20)
            
            // 連線動畫覆蓋層
            if webrtcManager.connectionStatus == .connecting {
                ConnectingOverlay()
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: setupTalkView)
    }
    
    private func setupTalkView() {
        requestMicrophonePermission()
        
        // 自動開始連線
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            startConnection()
        }
    }
    
    private func startConnection() {
        webrtcManager.connectionStatus = .connecting
        webrtcManager.startConnection(
            apiKey: apiKey,
            modelName: selectedModel,
            systemMessage: systemMessage,
            voice: selectedVoice
        )
    }
    
    private func endConversation() {
        // 停止連線
        webrtcManager.stopConnection()
        
        // 震動反饋
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        // 返回上一頁
        dismiss()
    }
    
    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            print("Microphone permission granted: \(granted)")
        }
    }
    
    @ViewBuilder
    private func HeaderView() -> some View {
        VStack(spacing: 10) {
            Text("AI 即時對話")
                .font(.largeTitle)
                .bold()
                .padding(.top, 12)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            HStack {
                Text("模型: \(modelDisplayName)")
                    .foregroundColor(.secondary)
                Text("•")
                    .foregroundColor(.secondary)
                Text("語音: \(selectedVoice.capitalized)")
                    .foregroundColor(.secondary)
            }
            .font(.title3)
            .padding(.bottom, 10)
        }
    }
    
    private var modelDisplayName: String {
        selectedModel.contains("mini") ? "GPT-4o Mini" : "GPT-4o"
    }
    
    @ViewBuilder
    private func ConnectionStatusView() -> some View {
        HStack {
            // Connection status indicator
            Circle()
                .frame(width: 12, height: 12)
                .foregroundColor(webrtcManager.connectionStatus.color)
            
            Text(webrtcManager.connectionStatus.description)
                .foregroundColor(webrtcManager.connectionStatus.color)
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.3), value: webrtcManager.connectionStatus)
            
            Spacer()
            
            if webrtcManager.connectionStatus == .connected {
                Text("🎤 可以開始對話了")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding(.horizontal)
        .onChange(of: webrtcManager.connectionStatus) { _ in
            switch webrtcManager.connectionStatus {
            case .connecting:
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            case .connected:
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            case .disconnected:
                webrtcManager.eventTypeStr = ""
            }
        }
    }
    
    @ViewBuilder
    private func ConnectingOverlay() -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // 連線動畫
                ZStack {
                    // 外圈
                    Circle()
                        .stroke(Color.blue.opacity(0.3), lineWidth: 8)
                        .frame(width: 100, height: 100)
                    
                    // 旋轉的進度圈
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(webrtcManager.connectionStatus == .connecting ? 360 : 0))
                        .animation(.linear(duration: 1.5).repeatForever(autoreverses: false), value: webrtcManager.connectionStatus == .connecting)
                    
                    // 中心圖標
                    Image(systemName: "waveform.path")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .scaleEffect(webrtcManager.connectionStatus == .connecting ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: webrtcManager.connectionStatus == .connecting)
                }
                
                VStack(spacing: 8) {
                    Text("正在連線到 AI 語音助手")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("模型: \(modelDisplayName) | 語音: \(selectedVoice.capitalized)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("請稍候...")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .opacity(0.7)
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(radius: 20)
            )
            .scaleEffect(webrtcManager.connectionStatus == .connecting ? 1.0 : 0.8)
            .opacity(webrtcManager.connectionStatus == .connecting ? 1.0 : 0.0)
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: webrtcManager.connectionStatus)
        }
    }
    
    // MARK: - Conversation View
    @ViewBuilder
    private func ConversationView() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("對話紀錄")
                    .font(.title)
                    .fontWeight(.semibold)
                Spacer()
                Text(webrtcManager.eventTypeStr)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.leading, 16)
            }
            .padding(.horizontal)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(webrtcManager.conversation) { msg in
                        MessageRow(msg: msg)
                    }
                }
                .padding()
            }
        }
    }
    
    // MARK: - Message Row
    @ViewBuilder
    private func MessageRow(msg: ConversationItem) -> some View {
        if msg.role == "user" {
            HStack(alignment: .center, spacing: 8) {
                Spacer()
                Text(msg.text.trimmingCharacters(in: .whitespacesAndNewlines))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.1), value: msg.text)
                    .font(.headline)
                Image(systemName: msg.roleSymbol)
                    .foregroundStyle(msg.roleColor)
                    .font(.title)
            }
            .contextMenu {
                Button("Copy") {
                    UIPasteboard.general.string = msg.text
                }
            }
            .padding(.bottom, msg.role == "assistant" ? 24 : 8)
        } else {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: msg.roleSymbol)
                    .font(.title)
                    .foregroundColor(msg.roleColor)
                Text(msg.text.trimmingCharacters(in: .whitespacesAndNewlines))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.1), value: msg.text)
                    .font(.headline)
            }
            .contextMenu {
                Button("Copy") {
                    UIPasteboard.general.string = msg.text
                }
            }
            .padding(.bottom, msg.role == "assistant" ? 24 : 8)
        }
        
    }
    
    // MARK: - Message Input
    @ViewBuilder
    private func MessageInputView() -> some View {
        HStack {
            TextField("Insert message...", text: $webrtcManager.outgoingMessage, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .focused($isTextFieldFocused)
            Button("Send") {
                webrtcManager.sendMessage()
                isTextFieldFocused = false
            }
            .disabled(webrtcManager.connectionStatus != .connected)
            .buttonStyle(.bordered)
        }
        .padding([.horizontal, .bottom])
    }
}

// MARK: - Models and Enums

struct ConversationItem: Identifiable {
    let id: String       // item_id from the JSON
    let role: String     // "user" / "assistant"
    var text: String     // transcript
    
    var roleSymbol: String {
        role.lowercased() == "user" ? "person.fill" : "sparkles"
    }
    
    var roleColor: Color {
        role.lowercased() == "user" ? colorType._49A07A : colorType.E7724F
    }
}

enum ConnectionStatus: String {
    case connected
    case connecting
    case disconnected
    
    var color: Color {
        switch self {
        case .connected:
            return .green
        case .connecting:
            return .yellow
        case .disconnected:
            return .red
        }
    }
    
    var description: String {
        switch self {
        case .connected:
            return "Connected"
        case .connecting:
            return "Connecting"
        case .disconnected:
            return "Not Connected"
        }
    }
}

#Preview {
    TalkView(
        selectedModel: "gpt-4o-mini-realtime-preview-2024-12-17",
        selectedVoice: "alloy"
    )
}
