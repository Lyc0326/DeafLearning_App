//
//  DetailSheetViewModel.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/7/8.
//

import SwiftUI
import AVFoundation

@MainActor
class DetailSheetViewModel: NSObject, ObservableObject {
    @Published var sentence: String
    @Published var viseme: [Viseme]
    @Published var audioData: Data
    @Published var videoAvatar: String
    @Published var currentVisemeIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isRecording: Bool = false
    @Published var recordedAudioData: Data = Data()
    @Published var audioLevels: [Float] = []
    @Published var pronunciationFeedback: PronunciationAssessment?
    @Published var isAnalyzing: Bool = false
    @Published var isPlayingRecording: Bool = false
    @Published var hasStartedPractice: Bool = false
    @Published var avatarVideoPlayer: AVPlayer?
    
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
    init(detail: Detail) {
        self.sentence = detail.sentence
        self.viseme = detail.viseme
        self.audioData = Data() // 將由音檔URL初始化
        self.videoAvatar = detail.videoAvatar
        super.init()
        
        // 初始化音檔數據
        if !detail.audioUrl.isEmpty {
            loadAudioData(from: detail.audioUrl)
        }
        
        // 初始化視頻播放器
        if !detail.videoAvatar.isEmpty {
            setupAvatarVideoPlayer()
        }
    }
    
    private func loadAudioData(from audioUrl: String) {
        guard !audioUrl.isEmpty else {
            print("❌ 音檔 URL 為空")
            return
        }
        
        // 檢查是否為 base64 編碼的音檔數據
        if let base64AudioData = Data(base64Encoded: audioUrl) {
            // 直接使用 base64 解碼的音檔數據
            self.audioData = base64AudioData
            print("✅ 成功載入 base64 音檔數據，大小: \(base64AudioData.count) bytes")
        } else {
            // 如果不是 base64，嘗試從 Bundle 載入本地檔案
            if let path = Bundle.main.path(forResource: audioUrl, ofType: "mp3") {
                let url = URL(fileURLWithPath: path)
                do {
                    self.audioData = try Data(contentsOf: url)
                    print("✅ 成功載入本地音檔: \(audioUrl).mp3")
                } catch {
                    print("❌ 載入本地音檔失敗: \(error.localizedDescription)")
                }
            } else {
                print("❌ 無法找到音檔檔案: \(audioUrl)")
            }
        }
    }
    
    private func setupAvatarVideoPlayer() {
        if let url = URL(string: videoAvatar) {
            avatarVideoPlayer = AVPlayer(url: url)
            avatarVideoPlayer?.isMuted = true
        }
    }
    
    deinit {
        playbackTimer?.invalidate()
        audioPlayer?.stop()
        recordingTimer?.invalidate()
        audioRecorder?.stop()
//        Task { @MainActor in
//            avatarVideoPlayer?.pause()
//        }
//        avatarVideoPlayer = nil
    }
    
    //MARK: Playback Control
    
    func togglePlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            startPlayback()
        }
    }
    
    private func startPlayback() {
        guard !audioData.isEmpty else { 
            print("❌ 音檔數據為空，無法播放")
            return 
        }
        
        // 停止其他音檔播放
        stopRecordingPlayback()
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            // audioData 已經是正確的音檔數據，不需要再次解碼
            audioPlayer = try AVAudioPlayer(data: audioData)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            
            let success = audioPlayer?.play() ?? false
            if success {
                // 開始視頻播放
                avatarVideoPlayer?.seek(to: .zero)
                avatarVideoPlayer?.play()
                
                isPlaying = true
                startVisemePlayback()
                print("✅ 開始播放句子示範")
            } else {
                print("❌ 音檔播放失敗")
            }
        } catch {
            print("❌ 播放錯誤: \(error.localizedDescription)")
        }
    }
    
    private func stopPlayback() {
        audioPlayer?.stop()
        avatarVideoPlayer?.pause()
        stopVisemePlayback()
        isPlaying = false
    }
    
    private func startVisemePlayback() {
        playbackStartTime = Date()
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateCurrentViseme()
            }
        }
    }
    
    private func updateCurrentViseme() {
        guard let startTime = playbackStartTime,
              !viseme.isEmpty else { return }
        
        let elapsedTimeMs = Date().timeIntervalSince(startTime) * 1000
        
        let newIndex = findVisemeIndex(for: elapsedTimeMs)
        if newIndex != currentVisemeIndex {
            currentVisemeIndex = newIndex
        }
        
        // 檢查播放是否結束
        if elapsedTimeMs > viseme.last?.timestamp ?? 0 {
            stopPlayback()
        }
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
    
    private func stopVisemePlayback() {
        playbackTimer?.invalidate()
        playbackTimer = nil
        playbackStartTime = nil
    }
    
    //MARK: Recording Control
    
    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        // 停止所有播放
        stopPlayback()
        stopRecordingPlayback()
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("recorded_sentence_\(Date().timeIntervalSince1970).wav")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ] as [String : Any]
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
            
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.prepareToRecord()
            
            let success = audioRecorder?.record() ?? false
            if success {
                isRecording = true
                hasStartedPractice = true
                startMonitoringAudioLevels()
                print("🎤 開始錄音練習")
            } else {
                print("❌ 無法開始錄音")
            }
        } catch {
            print("❌ 錄音初始化失敗: \(error.localizedDescription)")
        }
    }
    
    private func stopRecording() {
        audioRecorder?.stop()
        isRecording = false
        stopMonitoringAudioLevels()
        
        print("🎤 錄音結束，開始載入音檔...")
        
        // 載入錄製的音檔
        if let url = audioRecorder?.url {
            do {
                recordedAudioData = try Data(contentsOf: url)
                print("✅ 音檔載入成功，大小: \(recordedAudioData.count) bytes")
                
                // 自動開始分析
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.analyzePronunciation()
                }
            } catch {
                print("❌ 音檔載入失敗: \(error.localizedDescription)")
            }
        } else {
            print("❌ 無法獲取錄音檔案 URL")
        }
    }
    
    private func startMonitoringAudioLevels() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateAudioLevels()
            }
        }
    }
    
    private func updateAudioLevels() {
        audioRecorder?.updateMeters()
        let level = audioRecorder?.averagePower(forChannel: 0) ?? -60
        let normalizedLevel = max(0, (level + 60) / 60)
        
        audioLevels.append(normalizedLevel)
        if audioLevels.count > 50 {
            audioLevels.removeFirst()
        }
    }
    
    private func stopMonitoringAudioLevels() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        audioLevels.removeAll()
    }
    
    //MARK: Pronunciation Analysis
    
    private func analyzePronunciation() {
        guard !recordedAudioData.isEmpty else {
            print("❌ 沒有錄音數據可分析")
            return
        }
        
        isAnalyzing = true
        print("🔍 開始分析發音...")
        
        Task {
            do {
                let feedback = try await backendService.getPronunciationFeedback(
                    audioData: recordedAudioData,
                    referenceText: sentence
                )
                
                print("✅ 分析完成")
                print("📊 準確度: \(feedback.accuracyScore)")
                print("📊 流暢度: \(feedback.fluencyScore)")
                print("📊 完整度: \(feedback.completenessScore)")
                print("📊 發音分數: \(feedback.pronunciationScore)")
                
                await MainActor.run {
                    self.pronunciationFeedback = feedback
                    self.isAnalyzing = false
                }
            } catch {
                print("❌ 分析失敗: \(error.localizedDescription)")
                await MainActor.run {
                    self.isAnalyzing = false
                    // 可以在這裡顯示錯誤訊息給用戶
                }
            }
        }
    }
    
    //MARK: Recording Playback
    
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
        
        // 停止其他播放
        stopPlayback()
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            recordingPlayer = try AVAudioPlayer(data: recordedAudioData)
            recordingPlayer?.delegate = self
            recordingPlayer?.prepareToPlay()
            
            let success = recordingPlayer?.play() ?? false
            if success {
                isPlayingRecording = true
                print("▶️ 開始播放錄音")
                print("   錄音長度: \(recordingPlayer?.duration ?? 0) 秒")
            } else {
                print("❌ 錄音播放失敗")
            }
        } catch {
            print("❌ 錄音播放錯誤: \(error.localizedDescription)")
        }
    }
    
    private func stopRecordingPlayback() {
        recordingPlayer?.stop()
        recordingPlayer = nil
        isPlayingRecording = false
        print("⏹️ 停止播放錄音")
    }
}

// MARK: - AVAudioPlayerDelegate
extension DetailSheetViewModel: AVAudioPlayerDelegate {
    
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
extension DetailSheetViewModel: AVAudioRecorderDelegate {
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
