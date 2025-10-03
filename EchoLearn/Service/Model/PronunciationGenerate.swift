//
//  PronunciationGenerate.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

struct PronunciationGenerate: Codable {
    let referenceText: String
    let audioTemplate: String?
    
    enum CodingKeys: String, CodingKey {
        case referenceText = "reference_text"
        case audioTemplate = "audio_template"
    }
}
