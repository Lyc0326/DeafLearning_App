//
//  TalkSettingView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/28.
//

import SwiftUI
import AVFoundation

struct TalkSettingView: View {
    @State private var selectedModel: String = "gpt-4o-mini-realtime-preview-2024-12-17"
    @State private var selectedVoice: String = "alloy"
    @State private var showTalkView = false
    @StateObject private var voicePreviewManager = VoicePreviewManager()
    
    private let voiceOptions = [
        ("alloy", "溫和友善"),
        ("ash", "沉穩內斂"),
        ("coral", "活潑開朗"),
        ("echo", "清晰響亮"),
        ("sage", "智慧穩重"),
        ("shimmer", "輕快動人"),
    ]
    
    private let modelOptions = [
        "gpt-4o-mini-realtime-preview-2024-12-17",
        "gpt-4o-realtime-preview-2024-12-17"
    ]
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 40) {
                VStack(spacing: 10) {
                    
                    Text("AI 即時對話設定")
                        .font(.system(size: 50, weight: .bold))
                    
                    Text("設定您的 AI 對話夥伴")
                        .font(.title2)
                        .foregroundStyle(colorType.E7724F)
                        .fontWeight(.semibold)
                }
                
                VStack(spacing: 30) {
                    SettingCard(title: "AI 模型", icon: "brain.head.profile") {
                        Picker("模型", selection: $selectedModel) {
                            Text("GPT-4o Mini (快速)")
                                .tag("gpt-4o-mini-realtime-preview-2024-12-17")
                            Text("GPT-4o (高品質)")
                                .tag("gpt-4o-realtime-preview-2024-12-17")
                        }
                        .pickerStyle(.segmented)
                        .onAppear {
                            UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(Color("HomeRightText"))
                            UISegmentedControl.appearance().backgroundColor = UIColor(Color("test2"))
                            UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
                            UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor(Color("HomeRightText"))], for: .normal)
                        }
                    }
                    
                    SettingCard(title: "語音風格", icon: "speaker.wave.3") {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack(spacing: 4) {
                                Text("點擊")
                                Image(systemName: "play.fill")
                                    .foregroundColor(Color("HomeRightText"))
                                Text("按鈕可試聽 OpenAI 語音示範")
                            }
                            .font(.headline)
                            .foregroundColor(Color("HomeRightText"))
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                                ForEach(voiceOptions, id: \.0) { voice in
                                    VoiceOptionView(
                                        voiceName: voice.0,
                                        voiceDescription: voice.1,
                                        isSelected: selectedVoice == voice.0,
                                        isPlaying: voicePreviewManager.currentVoice == voice.0,
                                        onTap: {
                                            selectedVoice = voice.0
                                        },
                                        onPlayTap: {
                                            playVoiceDemo(voice.0)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    
                    Button {
                        showTalkView = true
                    } label: {
                        HStack(spacing: 15) {
                            Image(systemName: "message.circle.fill")
                                .font(.title)
                            Text("開始對話")
                                .font(.title)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.horizontal, 60)
                    .padding(.vertical, 20)
                    .background(
                        LinearGradient(colors: [colorType._49A07A, colorType.F5945E], startPoint: .trailing, endPoint: .leading)
                    )
                    .foregroundStyle(.white)
                    .cornerRadius(25)
                    .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    .disabled(selectedVoice.isEmpty)
                }
            }
            .padding(.horizontal, 30)
        }
        .navigationDestination(isPresented: $showTalkView) {
            TalkView(
                selectedModel: selectedModel,
                selectedVoice: selectedVoice
            )
        }
        .onDisappear {
            voicePreviewManager.stopPlaying()
        }
    }
    
    private func playVoiceDemo(_ voiceName: String) {
        print("TalkSettingView: 播放語音請求 - \(voiceName)")
        
        if voicePreviewManager.currentVoice == voiceName {
            // 如果正在播放同一個語音，停止播放
            print("停止當前播放的語音: \(voiceName)")
            voicePreviewManager.stopPlaying()
        } else {
            // 播放選中的語音示範
            print("開始播放語音: \(voiceName)")
            voicePreviewManager.playVoicePreview(voiceName)
        }
    }
}

struct SettingCard<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Color("HomeRightText"))
                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("HomeRightText"))
                Spacer()
            }
            
            content
        }
        .padding(20)
        .background(colorType.CCE3B6)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct VoiceOptionView: View {
    let voiceName: String
    let voiceDescription: String
    let isSelected: Bool
    let isPlaying: Bool
    let onTap: () -> Void
    let onPlayTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isSelected ? .white : .gray)
                        .font(.title3)
                    
                    Spacer()
                    
                    Button(action: onPlayTap) {
                        Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
                            .foregroundColor(isPlaying ? colorType.F6A77A : .white)
                            .font(.title2)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(voiceName.capitalized)
                        .font(.headline)
                        .foregroundColor(isSelected ? .white : .primary)
                    Text(voiceDescription)
                        .font(.caption)
                        .foregroundColor(isSelected ? .white : .secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color("HomeRightText") : Color("test2").opacity(0.7))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationStack {
        TalkSettingView()
    }
}
