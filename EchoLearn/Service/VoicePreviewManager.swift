//
//  VoicePreviewManager.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/28.
//

import SwiftUI
import AVFoundation

class VoicePreviewManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying = false
    @Published var currentVoice: String? = nil
    
    private var audioPlayer: AVAudioPlayer?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }
    
    func playVoicePreview(_ voiceName: String) {
        stopPlaying()
        
        print("嘗試播放語音: \(voiceName)")
        
        guard let audioURL = getAudioFileURL(for: voiceName) else {
            print("找不到語音檔案: \(voiceName)")
            playFallbackVoice(voiceName)
            return
        }
        
        print("找到音檔: \(audioURL.path)")
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            audioPlayer?.volume = 1.0
            
            currentVoice = voiceName
            isPlaying = true
            
            let success = audioPlayer?.play() ?? false
            print("播放狀態: \(success ? "成功" : "失敗")")
            
            if !success {
                playFallbackVoice(voiceName)
            }
        } catch {
            print("播放語音檔案失敗: \(error.localizedDescription)")
            playFallbackVoice(voiceName)
        }
    }
    
    func stopPlaying() {
        audioPlayer?.stop()
        isPlaying = false
        currentVoice = nil
    }
    
    private func getAudioFileURL(for voiceName: String) -> URL? {
        print("尋找音檔: \(voiceName)")
        
        // 首先嘗試 .mp3 格式
        if let url = Bundle.main.url(forResource: voiceName, withExtension: "mp3", subdirectory: "Audio/VoiceSamples") {
            print("找到 MP3 檔案: \(url.path)")
            return url
        }
        
        // 然後嘗試 .m4a 格式
        if let url = Bundle.main.url(forResource: voiceName, withExtension: "m4a", subdirectory: "Audio/VoiceSamples") {
            print("找到 M4A 檔案: \(url.path)")
            return url
        }
        
        // 嘗試不同的目錄結構
        if let url = Bundle.main.url(forResource: voiceName, withExtension: "mp3") {
            print("在根目錄找到 MP3 檔案: \(url.path)")
            return url
        }
        
        print("未找到任何音檔格式")
        return nil
    }
    
    private func playFallbackVoice(_ voiceName: String) {
        // 如果找不到音檔，使用系統語音作為備用
        let synthesizer = AVSpeechSynthesizer()
        let utterance = AVSpeechUtterance(string: "這是 \(voiceName) 語音的示範，實際音檔準備中。")
        
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW")
        utterance.rate = 0.5
        
        currentVoice = voiceName
        isPlaying = true
        
        synthesizer.speak(utterance)
        
        // 3秒後自動停止狀態
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.isPlaying = false
            self?.currentVoice = nil
        }
    }
    
    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        currentVoice = nil
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("音檔解碼錯誤: \(error?.localizedDescription ?? "未知錯誤")")
        isPlaying = false
        currentVoice = nil
    }
}
