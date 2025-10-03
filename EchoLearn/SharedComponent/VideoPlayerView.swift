//
//  VideoPlayerView.swift
//  EchoLearn
//
//  Created by System on 2025/6/27.
//

import SwiftUI
import AVKit
import AVFoundation

struct VideoPlayerView: View {
    let videoURL: String
    @Binding var player: AVPlayer?
    let isMuted: Bool
    @State private var isLoading = true
    @State private var hasError = false
    
    init(videoURL: String, player: Binding<AVPlayer?>, isMuted: Bool = false) {
        self.videoURL = videoURL
        self._player = player
        self.isMuted = isMuted
    }
    
    var body: some View {
        ZStack {
            if hasError {
                // 錯誤狀態
                Color.gray.opacity(0.3)
                    .overlay(
                        VStack {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.largeTitle)
                                .foregroundColor(.red)
                            Text("影片載入失敗")
                                .foregroundColor(.white)
                                .font(.caption)
                        }
                    )
            } else if isLoading {
                // 載入狀態
                Color.purple.opacity(0.6)
                    .overlay(
                        VStack {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(1.5)
                            Text("載入影片中...")
                                .foregroundColor(.white)
                                .font(.caption)
                                .padding(.top, 10)
                        }
                    )
            } else if let player = player {
                // 影片播放器
                VideoPlayer(player: player)
                    .onAppear {
                        // 設置播放器屬性
                        player.actionAtItemEnd = .none
                    }
            } else {
                // 預設狀態
                Color.purple.opacity(0.6)
                    .overlay(
                        VStack {
                            Image(systemName: "video.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.white)
                            Text("影片播放區域")
                                .foregroundStyle(.white)
                        }
                    )
            }
        }
        .cornerRadius(10)
        .onAppear {
            loadVideo()
        }
        .onChange(of: videoURL) { _, _ in
            loadVideo()
        }
        .onChange(of: player) { _, newPlayer in
            if newPlayer != nil {
                isLoading = false
                hasError = false
            }
        }
    }
    
    private func loadVideo() {
        guard !videoURL.isEmpty else {
            hasError = true
            isLoading = false
            player = nil
            return
        }
        
        guard let url = URL(string: videoURL) else {
            hasError = true
            isLoading = false
            player = nil
            return
        }
        
        isLoading = true
        hasError = false
        
        // 創建 AVPlayer 並設置給 binding
        let newPlayer = AVPlayer(url: url)
        // 根據參數設置是否靜音
        newPlayer.isMuted = isMuted
        
        // 簡單的延遲載入
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.player = newPlayer
            self.isLoading = false
            self.hasError = false
        }
    }
}

// 預覽
#Preview {
    @Previewable @State var player: AVPlayer? = nil
    return VideoPlayerView(videoURL: "https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4", player: $player)
        .frame(height: 300)
        .padding()
}
