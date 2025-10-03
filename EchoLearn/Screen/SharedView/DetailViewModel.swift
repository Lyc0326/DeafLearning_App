//
//  SharedViewModel.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

import SwiftUI
import Foundation
import AVFoundation
import Combine

@MainActor
class DetailViewModel: ObservableObject {
    @Published var storyOrScenario: storyOrScenario
    @Published var details: [Detail] = []
    @Published var isInitializing: Bool = false
    @Published var currentIndex: Int = 0
    @Published var currentVisemeIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isPlaybackCompleted: Bool = false
    @Published var errorMessage: String = ""
    @Published var videoPlayer: AVPlayer?
    @Published var avatarVideoPlayer: AVPlayer?
    
    private let backendService = BackendService.shared
    private var audioPlayer: AVAudioPlayer?
    private var playbackTimer: Timer?
    private var playbackStartTime: Date?
    
    //MARK:
    var currentDetail: Detail? {
        guard !details.isEmpty && currentIndex < details.count else {
            return nil
        }
        return details[currentIndex]
    }
    
    var currentVisemes: [Viseme] {
        return currentDetail?.viseme ?? []
    }
    
    var currentVisemeId: Int {
        guard currentVisemeIndex < currentVisemes.count else { return 0 }
        return currentVisemes[currentVisemeIndex].visemeId
    }
    
    var playButtonIcon: String {
        if isPlaybackCompleted {
            return "arrow.trianglehead.clockwise"
        } else if isPlaying {
            return "pause.circle.fill"
        } else {
            return "play.circle.fill"
        }
    }
    
    init(storyOrScenario: storyOrScenario) {
        self.storyOrScenario = storyOrScenario
    }
    
    
    //MARK: - Initialization
    func initDetailData() async {
        isInitializing = true
        
        let videoUrls: [String] = await initVideo(storyName: storyOrScenario.title)
        let videoAvatar: [String] = await initVideoAvatar(storyName: storyOrScenario.title)
        print(videoAvatar)
        
        var count = 0
        for sentence in storyOrScenario.sentence {
            let wordInfo = await initWordInfo(sentence: sentence)
            let viseme = await initViseme(sentence: sentence)
            
            let audioUrl = viseme.audioBase64
            let videoUrl = count < videoUrls.count ? videoUrls[count] : ""
            let videoAvatarUrl = count < videoAvatar.count ? videoAvatar[count] : ""
            
            self.details.append(
                Detail(sentence: sentence,
                       wordInfo: wordInfo,
                       viseme: viseme.visemeData,
                       audioUrl: audioUrl,
                       videoUrl: videoUrl,
                       videoAvatar: videoAvatarUrl
                      )
            )
            count += 1  // 修正：應該是 +1 而不是 +0
        }
        
        isInitializing = false
        setupVideoPlayer() // 初始化視頻播放器
    }
    
    private func initWordInfo(sentence: String) async -> [WordInfo] {
        do {
            let response: SegmentationResponse = try await backendService.segmentText(sentence)
            return response.foundWords
        } catch {
            return []
        }
    }
    
    private func initViseme(sentence: String) async -> VisemeResponse {
        do {
            let response: VisemeResponse = try await backendService.generateVisemeData(referenceText: sentence)
            return response
        } catch {
            return VisemeResponse(visemeData: [], audioBase64: "")
        }
    }
    
    private func initVideo(storyName: String) async -> [String] {
        do {
            let response: StoryVideoResponse = try await backendService.getStoryVideo(storyName: storyName)
            
            if response.success {
                return response.videoUrls
            }
        } catch {
            
        }
        return []
    }
    
    private func initVideoAvatar(storyName: String) async -> [String] {
        do {
            let response: StoryVideoResponse = try await backendService.getStoryAvatar(storyName: storyName)
            
            if response.success {
                return response.videoUrls
            }
        } catch {
            
        }
        return []
    }
    
    deinit {
        playbackTimer?.invalidate()
        audioPlayer?.stop()
    }
    
    
    //MARK: All Playback
    func togglePlayback() {
        if isPlaybackCompleted {
            resetPlaybackState()
            isPlaying = true
            startPlayback()
        } else {
            isPlaying.toggle()
            
            if isPlaying {
                startPlayback()
            } else {
                stopPlayback()
            }
        }
    }
    
    private func startPlayback() {
        guard let currentDetail = currentDetail else { return }
        
        startAudioPlayback(audioUrl: currentDetail.audioUrl)
        startVisemePlayback()
        startVideoPlayback(videoUrl: currentDetail.videoUrl)
        // 確保影片播放器保持靜音
        ensureVideoPlayersMuted()
    }
    
    private func stopPlayback() {
        stopAudioPlayback()
        stopVisemePlayback()
        stopVideoPlayback()
    }
    
    private func resetPlaybackState() {
        isPlaying = false
        isPlaybackCompleted = false
        currentVisemeIndex = 0
        setupVideoPlayer()
    }
    
    private func checkPlaybackCompletion(elapseTimeMs: Double) {
        if let player = audioPlayer, !player.isPlaying && elapseTimeMs > 0 {
            isPlaying = false
            isPlaybackCompleted = true
            stopPlayback()
        }
    }
    
    func previous() {
        stopPlayback()
        if canGoPrevious {
            currentIndex -= 1
            resetPlaybackState()
        }
    }
    
    func next() {
        stopPlayback()
        if canGoNext {
            currentIndex += 1
            resetPlaybackState()
        }
    }
    
    //MARK: Audio
    private func setupAudioSession() throws {
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try AVAudioSession.sharedInstance().setActive(true)
    }
    
    //MARK: Audio Playback with Base64 Data
    private func startAudioPlayback(audioUrl: String) {
        guard !audioUrl.isEmpty else {
            print("❌ 音檔數據為空")
            return
        }
        
        // 將 base64 字符串轉換為 Data
        guard let audioData = Data(base64Encoded: audioUrl) else {
            return
        }
        
        do {
            try setupAudioSession()
            
            // 直接從 Data 創建 AVAudioPlayer
            audioPlayer = try AVAudioPlayer(data: audioData)
            audioPlayer?.prepareToPlay()
            
            let success = audioPlayer?.play() ?? false

        } catch {
            print("❌ 音檔播放失敗: \(error.localizedDescription)")
            print("   錯誤詳情: \(error)")
        }
    }
    
    private func stopAudioPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
    
    //MARK: Viseme
    private func startVisemePlayback() {
        guard !currentVisemes.isEmpty else { return }
        
        playbackStartTime = Date()
        currentVisemeIndex = 0
        
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateVisemeForTime()
            }
        }
    }
    
    private func updateVisemeForTime() {
        guard !currentVisemes.isEmpty, let startTime = playbackStartTime else { return }
        
        let elapsedTimeMs: Double
        if let player = audioPlayer, player.isPlaying {
            elapsedTimeMs = player.currentTime * 1000
        } else {
            elapsedTimeMs = Date().timeIntervalSince(startTime) * 1000
        }
        
        let newIndex = findVisemeIndex(for: elapsedTimeMs)
        
        if currentVisemeIndex != newIndex {
            currentVisemeIndex = newIndex
        }
        
        checkPlaybackCompletion(elapseTimeMs: elapsedTimeMs)
    }
    
    private func findVisemeIndex(for elapsedTimeMs: Double) -> Int {
        var newIndex = 0
        for (index, viseme) in currentVisemes.enumerated() {
            if elapsedTimeMs >= viseme.timestamp {
                newIndex = index
            } else {
                break
            }
        }
        return newIndex
    }
    
    private func stopVisemePlayback() {
        playbackTimer?.invalidate()
        playbackTimer = nil
        playbackStartTime = nil
    }
    
    //MARK: Utils
    var canGoPrevious: Bool {
        return currentIndex > 0
    }
    
    var canGoNext: Bool {
        return currentIndex < details.count - 1
    }
    
    func parseTextWithWordInfo(sentence: String, wordInfos: [WordInfo]) -> [TextSegment] {
        var segments: [TextSegment] = []
        
        // 按照 startPos 排序 wordInfos
        let sortedWordInfos = wordInfos.sorted { $0.startPos < $1.startPos }
        
        var currentPosition = 0
        
        for wordInfo in sortedWordInfos {
            // 如果當前詞彙的開始位置前面還有文字，先加入普通文字
            if wordInfo.startPos > currentPosition {
                let startIndex = sentence.index(sentence.startIndex, offsetBy: currentPosition)
                let endIndex = sentence.index(sentence.startIndex, offsetBy: wordInfo.startPos)
                let beforeText = String(sentence[startIndex..<endIndex])
                
                if !beforeText.trimmingCharacters(in: .whitespaces).isEmpty {
                    segments.append(TextSegment(
                        text: beforeText,
                        isWordInfo: false,
                        wordInfo: nil
                    ))
                }
            }
            
            // 加入 WordInfo
            segments.append(TextSegment(
                text: wordInfo.word,
                isWordInfo: true,
                wordInfo: wordInfo
            ))
            
            // 更新當前位置
            currentPosition = wordInfo.endPos
        }
        
        // 如果句子最後還有剩餘文字，加入為普通文字
        if currentPosition < sentence.count {
            let startIndex = sentence.index(sentence.startIndex, offsetBy: currentPosition)
            let remainingText = String(sentence[startIndex...])
            
            if !remainingText.trimmingCharacters(in: .whitespaces).isEmpty {
                segments.append(TextSegment(
                    text: remainingText,
                    isWordInfo: false,
                    wordInfo: nil
                ))
            }
        }
        
        return segments
    }
    
    // MARK: - 確保影片播放器靜音
    private func ensureVideoPlayersMuted() {
        videoPlayer?.isMuted = true
        avatarVideoPlayer?.isMuted = true
    }
    
    //MARK: - Video Playback Control
    private func setupVideoPlayer() {
        guard let currentDetail = currentDetail else {
            videoPlayer = nil
            avatarVideoPlayer = nil
            return
        }
        
        // 設置主影片播放器
        if !currentDetail.videoUrl.isEmpty, let url = URL(string: currentDetail.videoUrl) {
            videoPlayer = AVPlayer(url: url)
            // 將主影片設為靜音，因為我們用音訊播放器來播放聲音
            videoPlayer?.isMuted = true
        } else {
            videoPlayer = nil
        }
        
        // 設置 avatar 影片播放器
        if !currentDetail.videoAvatar.isEmpty, let avatarUrl = URL(string: currentDetail.videoAvatar) {
            avatarVideoPlayer = AVPlayer(url: avatarUrl)
            // 將 avatar 影片設為靜音
            avatarVideoPlayer?.isMuted = true
        } else {
            avatarVideoPlayer = nil
        }
    }
    
    private func startVideoPlayback(videoUrl: String) {
        // 播放主影片
        if !videoUrl.isEmpty, let player = videoPlayer {
            player.isMuted = true  // 確保靜音
            player.seek(to: .zero)
            player.play()
        }
        
        // 播放 avatar 影片
        if let currentDetail = currentDetail, !currentDetail.videoAvatar.isEmpty, let avatarPlayer = avatarVideoPlayer {
            avatarPlayer.isMuted = true  // 確保靜音
            avatarPlayer.seek(to: .zero)
            avatarPlayer.play()
        }
    }
    
    private func stopVideoPlayback() {
        videoPlayer?.pause()
        avatarVideoPlayer?.pause()
    }
}
