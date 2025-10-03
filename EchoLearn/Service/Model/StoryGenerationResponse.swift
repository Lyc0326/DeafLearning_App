//
//  StoryGenerationResponse.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/25.
//

struct StoryGenerationResponse: Codable {
    let success: Bool
    let storyName: String
    let storySentences: [String]
    let message: String
    
    enum CodingKeys: String, CodingKey {
        case success, message
        case storyName = "story_name"
        case storySentences = "story_sentences"
    }
}
