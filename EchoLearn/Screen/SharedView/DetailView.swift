//
//  DetailView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

import SwiftUI
import AVFoundation
import AVKit

struct DetailView: View {
    @StateObject private var viewModel: DetailViewModel
    
    init(storyOrScenario: storyOrScenario) {
        _viewModel = StateObject(wrappedValue: DetailViewModel(storyOrScenario: storyOrScenario))
    }
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            VStack(alignment: .center, spacing: 10) {
                //MARK: title
                HStack(alignment: .center, spacing: 30) {
                    Image(viewModel.storyOrScenario.icon)
                        .resizable()
                        .frame(width: 60, height: 60)
                    VStack(alignment: .leading, spacing: 5) {
                        
                        Text(viewModel.storyOrScenario.title)
                            .font(.title)
                            .bold()
                        
                        Text(viewModel.storyOrScenario.level.rawValue)
                            .font(.title)
                            .foregroundColor(.secondary)
                            .bold()
                    }
                    
                    Spacer()
                }
                .padding(.leading)
                
                //MARK: 主要內容
                HStack {
                    // 影片播放區域
                    if let currentDetail = viewModel.currentDetail, !currentDetail.videoUrl.isEmpty {
                        VideoPlayerView(videoURL: currentDetail.videoUrl, player: $viewModel.videoPlayer, isMuted: true)
                            .aspectRatio(16/9, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                    } else {
                        Rectangle()
                            .fill(Color.purple.opacity(0.6))
                            .aspectRatio(16/9, contentMode: .fit)
                            .overlay(
                                VStack {
                                    Image(systemName: "video.fill")
                                        .font(.largeTitle)
                                        .foregroundStyle(.white)
                                    Text("無影片資料")
                                        .foregroundStyle(.white)
                                }
                            )
                            .cornerRadius(10)
                            .frame(maxWidth: .infinity)
                    }
                    
                    VStack(spacing: 10) {
                        // Avatar 影片播放區域
                        if let currentDetail = viewModel.currentDetail, !currentDetail.videoAvatar.isEmpty {
                            VideoPlayerView(videoURL: currentDetail.videoAvatar, player: $viewModel.avatarVideoPlayer, isMuted: true)
                                .frame(width: 200, height: 300)
                                .cornerRadius(10)
                        } else {
                            Rectangle()
                                .fill(Color.purple.opacity(0.6))
                                .frame(width: 200, height: 300)
                                .overlay(
                                    VStack {
                                        Image(systemName: "speaker.wave.2.fill")
                                            .font(.title)
                                            .foregroundStyle(.white)
                                        Text("音檔播放")
                                            .foregroundStyle(.white)
                                            .font(.caption)
                                    }
                                )
                                .cornerRadius(10)
                        }
                        
                        VisemeFace(visemes: viewModel.currentVisemes, currentVisemeId: viewModel.currentVisemeId, isPlaying: viewModel.isPlaying)
                    }
                    .frame(width: 250)
                }
                .frame(height: 500)
                
                //MARK: SubTitle
                if let currentDetail = viewModel.currentDetail {
                    let textSegments = viewModel.parseTextWithWordInfo(
                        sentence: currentDetail.sentence,
                        wordInfos: currentDetail.wordInfo
                    )
                    
                    // 檢查總字符數是否超過 20
                    let totalCharacters = textSegments.reduce(0) { $0 + $1.text.count }
                    
                    if totalCharacters > 20 {
                        // 使用 FlowLayout 進行換行
                        FlowLayout(spacing: 8, alignment: .center) {
                            ForEach(textSegments, id: \.self) { textSegment in
                                if textSegment.isWordInfo, let wordInfo = textSegment.wordInfo {
                                    SubTitle(wordInfo: wordInfo)
                                } else {
                                    Text(textSegment.text)
                                        .font(.largeTitle)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    } else {
                        // 字符數少於等於 20，使用原來的 HStack
                        HStack {
                            ForEach(textSegments, id: \.self) { textSegment in
                                if textSegment.isWordInfo, let wordInfo = textSegment.wordInfo {
                                    SubTitle(wordInfo: wordInfo)
                                } else {
                                    Text(textSegment.text)
                                        .font(.largeTitle)
                                }
                            }
                        }
                    }
                }
                
                HStack(spacing: 25) {
                    Button {
                        viewModel.previous()
                    } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 50))
                    }
                    .disabled(!viewModel.canGoPrevious)
                    
                    Button {
                        viewModel.togglePlayback()
                    } label: {
                        Image(systemName: viewModel.playButtonIcon)
                            .font(.system(size: 75))
                            .foregroundStyle(.blue)
                    }
                    
                    Button {
                        viewModel.next()
                    } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 50))
                    }
                    .disabled(!viewModel.canGoNext)
                    .overlay(
                        NavigationLink {
                            if let currentDetail = viewModel.currentDetail {
                                DetailSheetView(detail: currentDetail)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "waveform")
                                Text("練習")
                            }
                            .font(.largeTitle)
                            .frame(width: 150, height: 80)
                            .background(colorType.E7724F)
                            .foregroundStyle(.white)
                            .cornerRadius(20)
                        }
                            .offset(x: 200)
                    )
                }
                .padding(.top, 5)
            }
            .padding(.horizontal, 20)
            
            if viewModel.isInitializing {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.3))
            }
        }
        .task {
            await viewModel.initDetailData()
        }
    }
}

#Preview {
    NavigationStack {
        DetailView(storyOrScenario: MyData.story[3])
    }
}
