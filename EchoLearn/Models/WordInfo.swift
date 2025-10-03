//
//  WordInfo.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

struct WordInfo: Codable, Hashable {
    let word: String
    let level: String
    let category: String
    let pronunciation: String
    let frequency: String
    let startPos: Int
    let endPos: Int
    var complete: Bool?

    enum CodingKeys: String, CodingKey {
        case word, level, category, pronunciation, frequency, complete
        case startPos = "start_pos"
        case endPos = "end_pos"
    }
}
