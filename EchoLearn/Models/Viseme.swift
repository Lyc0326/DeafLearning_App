//
//  VisemeData.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

struct Viseme: Codable, Equatable, Hashable {
    let visemeId: Int
    let timestamp: Double

    enum CodingKeys: String, CodingKey {
        case visemeId = "viseme_id"
        case timestamp
    }
}
