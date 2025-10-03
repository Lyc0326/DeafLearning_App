//
//  Vocala.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

import SwiftUI
import AVFoundation
import WebKit

struct VocabularyView: View {
    @StateObject private var viewModel: VocabularyViewModel
    
    init(wordInfo: WordInfo) {
        _viewModel = StateObject(wrappedValue: VocabularyViewModel(wordInfo: wordInfo))
    }
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 50) {
                // 頂部區域
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 15) {
                        Text(viewModel.wordInfo.level)
                            .font(.largeTitle)
                            .fontWeight(.semibold)
                        Text("類別：" + viewModel.wordInfo.category)
                            .font(.title)
                            .foregroundStyle(colorType._49A07A)
                            .fontWeight(.semibold)
//                        Text("口語/書面每百萬詞頻：" + viewModel.wordInfo.frequency)
//                            .font(.title3)
//                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 15) {
                        // 標題居中
                        Text(viewModel.wordInfo.word)
                            .font(.system(size: 70, weight: .bold))
                            .foregroundColor(.black)
                            .padding(5)
                            .background(generateColor(wordInfo: viewModel.wordInfo).opacity(0.3))
                            .cornerRadius(10)
                        
                        Text(viewModel.wordInfo.pronunciation)
                            .font(.largeTitle)
                            .fontWeight(.semibold)
                            .italic()
                    }
                    
                    Spacer()
                    
                    Button {
                        viewModel.isFavorite.toggle()
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "bookmark.fill" :"bookmark")
                            .font(.system(size: 50))
                    }
                }
                
                // 中間三個卡片區域
                HStack(alignment: .center, spacing: 40) {
                    // AI 臉部卡片 / Vocabulary 影片
                    VStack {
                        if viewModel.hasVocabularyVideo && !viewModel.vocabularyVideoUrls.isEmpty {
                            // 顯示 vocabulary 影片（靜音播放）
                            VideoPlayerView(videoURL: viewModel.vocabularyVideoUrls, player: $viewModel.vocabularyVideoPlayer, isMuted: true)
                                .frame(width: 200, height: 300)
                                    .cornerRadius(15)
                        } else {
                            Rectangle()
                                .fill(Color.purple.opacity(0.6))
                                .frame(height: 300)
                                .cornerRadius(15)
                                .overlay(
                                    VStack {
                                        Spacer()
                                        Text("AI 臉部")
                                            .font(.title2)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white)
                                        Spacer()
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
                            FeedbackView(feedback: feedback)
                        } else {
                            FeedbackIntroView()
                        }
                    }
                    
                    VisemeFace(visemes: viewModel.viseme,
                               currentVisemeId: viewModel.currentVisemeId,
                               isPlaying: viewModel.isPlaying)
                }
                .padding(.horizontal, 30)
                
                // 底部發音和播放按鈕
                HStack(spacing: 20) {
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
                    
                    Button {
                        viewModel.toggleRecording()
                    } label: {
                        HStack {
                            Image(systemName: viewModel.isRecording ? "stop.circle.fill" : "microphone.fill")
                            Text(viewModel.isRecording ? "開始分析" : "開始練習")
                        }
                        .font(.largeTitle)
                        .padding(25)
                        .background(viewModel.isRecording ? colorType.CCE3B6 : colorType.E7724F)
                        .foregroundStyle(.white)
                        .cornerRadius(20)
                    }
                    .disabled(viewModel.isAnalyzing)
                    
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
                    .disabled(!viewModel.hasStartedPractice || viewModel.recordedAudioData.isEmpty)
                }
            }
            .padding(.horizontal, 50)
        }
        .task {
            await viewModel.initData()
        }
    }
}

// 分數卡片組件
struct ScoreCard: View {
    let title: String
    let score: Double
    let color: Color
    
    var body: some View {
        HStack(spacing: 5) {
            Text(title)
                .font(.caption)
                .bold()
                .foregroundColor(.secondary)
            
            Text(String(format: "%.1f", score))
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}

#Preview {
    ScoreCard(title: "準確度", score: 80, color: .purple)
}

struct FeedbackView: View {
    let feedback: PronunciationAssessment
    
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("發音分析結果")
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

struct FeedbackIntroView: View {
    var body: some View {
        VStack {
            VStack(spacing: 15) {
                HStack(alignment: .top) {
                    VStack(spacing: 15) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(colorType._49A07A)
                        
                        Text("播放範例")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("點擊播放示範，會播放語音以及示範影片。")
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
                        
                        Text("點擊開始練習，說出單詞後會進行分析並給予建議。")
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
    }
}

#Preview {
    FeedbackIntroView()
}

#Preview {
    FeedbackView(feedback: PronunciationAssessment(
        accuracyScore: 80,
        fluencyScore: 85,
        completenessScore: 70,
        pronunciationScore: 60,
        suggestion: "堅定應該要如何進行發音，...堅定應該要如何進行發音，...堅定應該要如何進行發音，...堅定應該要如何進行發音，...堅定應該要如何進行發音，...堅定應該要如何進行發音，..."))
}

#Preview {
    VocabularyView(wordInfo: WordInfo(
        word: "工作",
        level: "精熟 第5級",
        category: "個人資料",
        pronunciation: "ㄐㄧㄢ / ㄉㄧㄥˋ / jiān dìng",
        frequency: "28 / 37",
        startPos: 0,
        endPos: 0,
        complete: false))
}
