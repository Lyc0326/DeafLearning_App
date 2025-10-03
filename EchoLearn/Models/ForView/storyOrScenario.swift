//
//  StoryData.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

struct storyOrScenario {
    let icon: String
    let title: String
    let level: wordLevel
    let sentence: [String]
}

enum Type {
    case story
    case scenario
}
