//
//  DetailSheetView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/7/8.
//

import SwiftUI
import AVFoundation

struct DetailSheetView: View {
    @StateObject private var viewModel: DetailSheetViewModel
    
    init(detail: Detail) {
        _viewModel = StateObject(wrappedValue: DetailSheetViewModel(detail: detail))
    }
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 50) {
                // 頂部區域 - 句子展示
                VStack(spacing: 15) {
                    
                    Text(viewModel.sentence)
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.black)
                        .padding(15)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(15)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                }
                .padding(.horizontal, 30)
                
                // 中間三個卡片區域
                HStack(alignment: .center, spacing: 40) {
                    // Avatar 影片卡片
                    VStack {
                        if !viewModel.videoAvatar.isEmpty {
                            VideoPlayerView(videoURL: viewModel.videoAvatar, player: $viewModel.avatarVideoPlayer, isMuted: true)
                                .frame(width: 200, height: 300)
                                .cornerRadius(15)
                        } else {
                            Rectangle()
                                .fill(Color.purple.opacity(0.6))
                                .frame(width: 200, height: 300)
                                .cornerRadius(15)
                                .overlay(
                                    VStack(spacing: 20) {
                                        Image(systemName: "person.fill")
                                            .font(.title)
                                            .foregroundStyle(.white)
                                        Text("口型播放")
                                            .font(.title2)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white)
                                    }
                                )
                        }
                    }
                    
                    // 音頻內容/分析結果卡片
                    VStack {
                        if viewModel.isRecording {
                            AudioVisualizer(audioLevels: viewModel.audioLevels)
                                .frame(width: 500, height: 300)
                                .background(Color.gray.opacity(0.1))
                                .border(Color.gray.opacity(0.5), width: 1)
                                .shadow(radius: 10)
                                .cornerRadius(10)
                        } else if viewModel.isAnalyzing {
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("正在分析發音...")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                            }
                            .frame(width: 500, height: 300)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .border(Color.gray.opacity(0.5), width: 1)
                            .shadow(radius: 10)
                            .cornerRadius(10)
                        } else if let feedback = viewModel.pronunciationFeedback {
                            SentenceFeedbackView(feedback: feedback)
                        } else {
                            SentenceFeedbackIntroView()
                        }
                    }
                    
                    // Viseme 臉部
                    VisemeFace(visemes: viewModel.viseme,
                               currentVisemeId: viewModel.currentVisemeId,
                               isPlaying: viewModel.isPlaying)
                }
                .padding(.horizontal, 30)
                
                // 底部發音和播放按鈕
                HStack(spacing: 20) {
                    // 播放示範按鈕
                    Button {
                        viewModel.togglePlayback()
                    } label: {
                        HStack {
                            Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            Text(viewModel.isPlaying ? "暫停播放" : "播放示範")
                        }
                        .font(.largeTitle)
                        .padding(25)
                        .background(viewModel.isPlaying ? colorType.F6A77A : colorType._49A07A)
                        .foregroundStyle(.white)
                        .cornerRadius(20)
                    }
                    .disabled(viewModel.isRecording || viewModel.isAnalyzing)
                    
                    // 練習錄音按鈕
                    Button {
                        viewModel.toggleRecording()
                    } label: {
                        HStack {
                            Image(systemName: viewModel.isRecording ? "stop.circle.fill" : "microphone.fill")
                            Text(viewModel.isRecording ? "停止錄音" : "開始練習")
                        }
                        .font(.largeTitle)
                        .padding(25)
                        .background(viewModel.isRecording ? colorType.CCE3B6 : colorType.E7724F)
                        .foregroundStyle(.white)
                        .cornerRadius(20)
                    }
                    .disabled(viewModel.isAnalyzing || viewModel.isPlaying)
                    
                    // 播放錄音按鈕
                    Button {
                        viewModel.toggleRecordingPlayback()
                    } label: {
                        HStack {
                            Image(systemName: viewModel.isPlayingRecording ? "stop.circle.fill" : "headphones")
                                .font(.largeTitle)
                            Text(viewModel.isPlayingRecording ? "停止播放" : "播放錄音")
                                .font(.largeTitle)
                        }
                        .padding(25)
                        .background(viewModel.hasStartedPractice ? colorType._258165 : Color.gray.opacity(0.7))
                        .foregroundStyle(.white)
                        .cornerRadius(20)
                    }
                    .disabled(!viewModel.hasStartedPractice || viewModel.recordedAudioData.isEmpty || viewModel.isRecording || viewModel.isAnalyzing || viewModel.isPlaying)
                }
            }
            .padding(.horizontal, 50)
        }
    }
}

// 句子回饋視圖組件
struct SentenceFeedbackView: View {
    let feedback: PronunciationAssessment
    
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("句子發音分析結果")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            HStack(alignment: .top, spacing: 30) {
                VStack(spacing: 5) {
                    ScoreCard(title: "準確", score: feedback.accuracyScore, color: .blue)
                    ScoreCard(title: "韻律", score: feedback.pronunciationScore, color: .green)
                    ScoreCard(title: "流暢", score: feedback.fluencyScore, color: .orange)
                    ScoreCard(title: "完整", score: feedback.completenessScore, color: .purple)
                }
                if !feedback.suggestion.isEmpty {
                    VStack(alignment: .center, spacing: 5) {
                        ScrollView(showsIndicators: false) {
                            Text("改進建議:")
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Text(feedback.suggestion)
                                .foregroundColor(.primary)
                                .padding(10)
                                .background(Color.yellow.opacity(0.2))
                                .cornerRadius(8)
                                .multilineTextAlignment(.leading)
                        }
                    }
                }
            }
        }
        .padding()
        .frame(width: 500, height: 300)
        .border(Color.gray.opacity(0.5), width: 1.5)
        .cornerRadius(5)
    }
}

struct SentenceFeedbackIntroView: View {
    var body: some View {
        VStack {
            VStack(spacing: 15) {
                HStack(alignment: .top) {
                    VStack(spacing: 15) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(colorType._49A07A)
                        
                        Text("播放示範")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("聆聽完整句子的正確發音，同時觀看口型示範。")
                            .font(.title3)
                        
                        Spacer()
                    }
                    .padding()
                    .background(colorType.CCE3B6.opacity(0.4))
                    .cornerRadius(15)
                    .frame(maxWidth: .infinity)
                        
                    VStack(spacing: 15) {
                        Image(systemName: "microphone.fill")
                            .font(.system(size: 40))
                            .foregroundColor(colorType.E7724F)
                        
                        Text("開始練習")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("錄製你的發音，系統會分析準確度、流暢度並提供改進建議。")
                            .font(.title3)
                        Spacer()
                    }
                    .padding()
                    .background(colorType.F6A77A.opacity(0.4))
                    .cornerRadius(15)
                    .frame(maxWidth: .infinity)
                }
                
                HStack(spacing: 10) {
                    Image(systemName: "headphones")
                        .foregroundColor(colorType._258165)
                    Text("錄音完成後，可以播放自己的錄音進行對比")
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(width: 500, height: 300)
        .background(Color.white.opacity(0.8))
        .border(Color.gray.opacity(0.5), width: 1.5)
        .cornerRadius(15)
        .shadow(radius: 2)
    }
}

#Preview {
    NavigationStack {
        DetailSheetView(detail: Detail(
            sentence: "從前，有三隻小豬，它們決定離開家，做自己的房子。",
            wordInfo: [],
            viseme: [
                Viseme(visemeId: 0, timestamp: 50),
                Viseme(visemeId: 6, timestamp: 137.5),
                Viseme(visemeId: 19, timestamp: 400)
            ],
            audioUrl: "threePigStoryData_01",
            videoUrl: "",
            videoAvatar: ""
        ))
    }
}
