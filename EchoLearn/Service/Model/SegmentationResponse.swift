//
//  SegmentationResponse.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

struct SegmentationResponse: Codable {
    let foundWords: [WordInfo]
    
    enum CodingKeys: String, CodingKey {
        case foundWords = "found_words"
    }
}
