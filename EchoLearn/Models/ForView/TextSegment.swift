//
//  TextSegment.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/22.
//

import SwiftUI

struct TextSegment: Hashable {
    let id = UUID()
    let text: String
    let isWordInfo: Bool
    let wordInfo: WordInfo?
}
