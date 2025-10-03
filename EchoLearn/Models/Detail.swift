//
//  DetailData.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

struct Detail: Codable, Hashable, Equatable {
    let sentence: String //story sentence in videos
    let wordInfo: [WordInfo] 
    let viseme: [Viseme]
    let audioUrl: String // video URL
    let videoUrl: String // video URL
    let videoAvatar: String // avatar URL
}
