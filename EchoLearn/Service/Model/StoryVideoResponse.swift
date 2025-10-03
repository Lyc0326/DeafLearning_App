//
//  StoryVideoResponse.swift
//  EchoLearn
//
//  Created by System on 2025/6/27.
//

import Foundation

struct StoryVideoResponse: Codable {
    let success: Bool
    let found: Bool
    let storyName: String
    let totalVideos: Int
    let videoUrls: [String]
    let videos: [VideoInfo]
    let storyFolder: String
    let message: String
    
    enum CodingKeys: String, CodingKey {
        case success, found, message
        case storyName = "story_name"
        case totalVideos = "total_videos"
        case videoUrls = "video_urls"
        case videos
        case storyFolder = "story_folder"
    }
}

struct VideoInfo: Codable {
    let videoUrl: String
    let fileName: String?
    let fileSize: Int?
    let lastModified: String?
    
    enum CodingKeys: String, CodingKey {
        case videoUrl = "video_url"
        case fileName = "file_name"
        case fileSize = "file_size"
        case lastModified = "last_modified"
    }
}
