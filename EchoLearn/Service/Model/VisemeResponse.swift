//
//  VisemeResponse.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

struct VisemeResponse: Codable {
    let visemeData: [Viseme]
    let audioBase64: String
    
    enum CodingKeys: String, CodingKey {
        case visemeData = "visemes"
        case audioBase64 = "audio_base64"
    }
}
