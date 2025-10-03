//
//  VocabularyViewModel.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/22.
//

import SwiftUI
import AVFoundation

@MainActor
class VocabularyViewModel: NSObject, ObservableObject {
    @Published var viseme: [Viseme] = []
    @Published var wordInfo: WordInfo
    @Published var audioData: Data = Data()
    @Published var currentVisemeIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isInitializing: Bool = false
    @Published var isRecording: Bool = false
    @Published var recordedAudioData: Data = Data()
    @Published var audioLevels: [Float] = []
    @Published var pronunciationFeedback: PronunciationAssessment?
    @Published var isAnalyzing: Bool = false
    @Published var isPlayingRecording: Bool = false
    @Published var hasStartedPractice: Bool = false
    @Published var vocabularyVideoUrls: String = ""
    @Published var hasVocabularyVideo: Bool = false
    @Published var vocabularyVideoPlayer: AVPlayer?
    @Published var isFavorite: Bool = false
    
    private let backendService = BackendService.shared
    private var audioPlayer: AVAudioPlayer?
    private var recordingPlayer: AVAudioPlayer?
    private var playbackTimer: Timer?
    private var playbackStartTime: Date?
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    
    var currentVisemeId: Int {
        guard currentVisemeIndex < viseme.count else { return 0 }
        return viseme[currentVisemeIndex].visemeId
    }
    
    //MARK: Initializer
    init(wordInfo: WordInfo) {
        self.wordInfo = wordInfo
        super.init()
    }
    
    func initData() async {
        self.isInitializing = true
        
        // 並行獲取 viseme 和 vocabulary 影片
        async let visemeResponse = initViseme(sentence: wordInfo.word)
        async let vocabularyVideos = initVocabularyVideos(name: wordInfo.word)
        
        let (visemeResult, videosResult) = await (visemeResponse, vocabularyVideos)
        
        self.viseme = visemeResult.visemeData
        self.audioData = Data(Data(base64Encoded: visemeResult.audioBase64) ?? Data())
        self.vocabularyVideoUrls = videosResult
        self.hasVocabularyVideo = !videosResult.isEmpty
        
        self.isInitializing = false
    }
    
    private func initViseme(sentence: String) async -> VisemeResponse {
        do {
            let response: VisemeResponse = try await backendService.generateVisemeData(referenceText: sentence)
            return response
        } catch {
            print("Error generating viseme data: \(error)")
            return VisemeResponse(visemeData: [], audioBase64: "")
        }
    }
    
    private func initVocabularyVideos(name: String) async -> String {
        do {
            let response: S3VideoSearchResponse = try await backendService.getVocabularyVideo(name: name)
            
            if response.success && response.exists {
                return response.videoUrls[0]
            }
        } catch {
            print("Error fetching vocabulary videos: \(error)")
        }
        return ""
    }
    
    deinit {
        playbackTimer?.invalidate()
        audioPlayer?.stop()
        recordingTimer?.invalidate()
        audioRecorder?.stop()
    }
    
    //MARK: All Playback
    
    func togglePlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            startPlayback()
        }
    }
    
    private func startPlayback() {
        guard !audioData.isEmpty else { return }
        
        do {
            try setupAudioSession()
            startAudioPlayback(data: audioData)
            startVisemePlayback()
            startVocabularyVideoPlayback()
            isPlaying = true
        } catch {
            print("Failed to start playback: \(error)")
        }
    }
    
    private func stopPlayback() {
        isPlaying = false
        stopAudioPlayback()
        stopVisemePlayback()
        stopVocabularyVideoPlayback()
        currentVisemeIndex = 0
    }
    
    private func checkPlaybackCompletion(elapseTimeMs: Double) {
        if let player = audioPlayer, !player.isPlaying && elapseTimeMs > 0 {
            isPlaying = false
            stopPlayback()
        }
    }
    
    //MARK: Audio
    private func setupAudioSession() throws {
        try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try AVAudioSession.sharedInstance().setActive(true)
    }
    
    private func startAudioPlayback(data: Data) {
        do {
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.delegate = self
            audioPlayer?.play()
        } catch {
            print("Failed to create audio player: \(error)")
        }
    }
    
    private func stopAudioPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
    
    //MARK: Viseme
    private func startVisemePlayback() {
        guard !viseme.isEmpty else { return }
        
        playbackStartTime = Date()
        currentVisemeIndex = 0
        
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) {
            [weak self] _ in
            Task {@MainActor in
                self?.updateVisemeForTime()
            }
        }
    }
    
    private func stopVisemePlayback() {
        playbackTimer?.invalidate()
        playbackTimer = nil
        playbackStartTime = nil
    }
    
    private func updateVisemeForTime() {
        guard !viseme.isEmpty, let startTime = playbackStartTime else { return }
        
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
        for (index, viseme) in viseme.enumerated() {
            if elapsedTimeMs >= viseme.timestamp {
                newIndex = index
            } else {
                break
            }
        }
        return newIndex
    }
    
    //MARK: Recording
    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            hasStartedPractice = true  // 標記用戶已開始練習
            startRecording()
        }
    }
    
    private func startRecording() {
        print("🎤 開始錄音...")
        
        // 設置錄音會話
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("❌ 無法設置音頻會話: \(error)")
            return
        }
        
        // 創建錄音文件 URL
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioURL = documentsPath.appendingPathComponent("recording.wav")
        
        // 錄音設置
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioURL, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            isRecording = true
            audioLevels.removeAll()
            
            // 開始監控音頻級別
            startAudioLevelMonitoring()
            
            print("✅ 錄音開始")
        } catch {
            print("❌ 無法開始錄音: \(error)")
        }
    }
    
    private func stopRecording() {
        print("🛑 停止錄音...")
        
        audioRecorder?.stop()
        recordingTimer?.invalidate()
        recordingTimer = nil
        isRecording = false
        
        // 讀取錄音檔案
        if let audioRecorder = audioRecorder {
            do {
                recordedAudioData = try Data(contentsOf: audioRecorder.url)
                print("✅ 錄音完成，檔案大小: \(recordedAudioData.count) bytes")
                
                // 開始分析
                Task {
                    await analyzePronunciation()
                }
            } catch {
                print("❌ 無法讀取錄音檔案: \(error)")
            }
        }
    }
    
    private func startAudioLevelMonitoring() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateAudioLevel()
            }
        }
    }
    
    private func updateAudioLevel() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }
        
        recorder.updateMeters()
        let averagePower = recorder.averagePower(forChannel: 0)
        let normalizedLevel = pow(10, averagePower / 20) // 轉換為線性值
        
        // 添加到音頻級別陣列，保持最多 50 個值
        audioLevels.append(Float(normalizedLevel))
        if audioLevels.count > 50 {
            audioLevels.removeFirst()
        }
    }
    
    private func analyzePronunciation() async {
        guard !recordedAudioData.isEmpty else { return }
        
        isAnalyzing = true
        print("🔍 開始分析發音...")
        
        do {
            let feedback = try await backendService.getPronunciationFeedback(
                audioData: recordedAudioData,
                referenceText: wordInfo.word
            )
            
            print(feedback)
            
            pronunciationFeedback = feedback
            print("✅ 分析完成")
            print("📊 準確度: \(feedback.accuracyScore)")
            print("📊 流暢度: \(feedback.fluencyScore)")
            print("📊 完整度: \(feedback.completenessScore)")
            print("📊 發音分數: \(feedback.pronunciationScore)")
            
        } catch {
            print("❌ 分析失敗: \(error)")
        }
        
        isAnalyzing = false
    }
    
    //MARK: - Recording Playback
    func toggleRecordingPlayback() {
        if isPlayingRecording {
            stopRecordingPlayback()
        } else {
            startRecordingPlayback()
        }
    }
    
    private func startRecordingPlayback() {
        guard !recordedAudioData.isEmpty else {
            print("❌ 沒有錄音資料可播放")
            return
        }
        
        do {
            // 停止示範音檔播放
            if isPlaying {
                togglePlayback()
            }
            
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            recordingPlayer = try AVAudioPlayer(data: recordedAudioData)
            recordingPlayer?.delegate = self
            recordingPlayer?.prepareToPlay()
            
            let success = recordingPlayer?.play() ?? false
            if success {
                isPlayingRecording = true
                print("✅ 開始播放錄音")
                print("   錄音長度: \(recordingPlayer?.duration ?? 0) 秒")
            } else {
                print("❌ 錄音播放失敗")
            }
        } catch {
            print("❌ 錄音播放錯誤: \(error)")
        }
    }
    
    private func stopRecordingPlayback() {
        recordingPlayer?.stop()
        recordingPlayer = nil
        isPlayingRecording = false
        print("⏹️ 停止播放錄音")
    }
    
    // MARK: - Vocabulary Video Playback
    func toggleVocabularyVideoPlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            startVocabularyVideoPlayback()
        }
    }
    
    private func startVocabularyVideoPlayback() {
        guard let player = vocabularyVideoPlayer else { return }
        player.seek(to: .zero)
        player.play()
    }
    
    private func stopVocabularyVideoPlayback() {
        vocabularyVideoPlayer?.pause()
    }
}

// MARK: - AVAudioPlayerDelegate
extension VocabularyViewModel: AVAudioPlayerDelegate {
    
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            if flag {
                if player == self.recordingPlayer {
                    self.isPlayingRecording = false
                    self.recordingPlayer = nil
                    print("✅ 錄音播放完成")
                } else {
                    self.stopPlayback()
                }
            }
        }
    }
    
    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            print("Audio player decode error: \(error?.localizedDescription ?? "Unknown error")")
            if player == self.recordingPlayer {
                self.stopRecordingPlayback()
            } else {
                self.stopPlayback()
            }
        }
    }
}

// MARK: - AVAudioRecorderDelegate
extension VocabularyViewModel: AVAudioRecorderDelegate {
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task { @MainActor in
            print("🎤 錄音結束，成功: \(flag)")
        }
    }
    
    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            print("❌ 錄音編碼錯誤: \(error?.localizedDescription ?? "Unknown error")")
            self.isRecording = false
        }
    }
}
