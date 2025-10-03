//
//  PronunciationAssessment.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

struct PronunciationAssessment: Codable {
    let accuracyScore: Double
    let fluencyScore: Double
    let completenessScore: Double
    let pronunciationScore: Double
    let suggestion: String

    enum CodingKeys: String, CodingKey {
        case accuracyScore = "accuracy_score"
        case fluencyScore = "fluency_score"
        case completenessScore = "completeness_score"
        case pronunciationScore = "pronunciation_score"
        case suggestion
    }
}
