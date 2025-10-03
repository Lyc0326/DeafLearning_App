//
//  S3VideoSearchResponse.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/29.
//

import Foundation

struct S3VideoSearchResponse: Codable {
    let success: Bool
    let exists: Bool
    let folderType: String
    let name: String
    let pattern: String
    let folderPath: String
    let totalFiles: Int
    let files: [S3VideoFile]
    let message: String?
    
    // 計算屬性：從 files 中提取所有的 video URL
    var videoUrls: [String] {
        return files.map { $0.fileUrl }
    }
    
    enum CodingKeys: String, CodingKey {
        case success, exists, name, pattern, message
        case folderType = "folder_type"
        case folderPath = "folder_path"
        case totalFiles = "total_files"
        case files
    }
}

struct S3VideoFile: Codable {
    let filename: String
    let fileUrl: String
    let fileSize: Int?
    let lastModified: String?
    
    enum CodingKeys: String, CodingKey {
        case filename
        case fileUrl = "file_url"
        case fileSize = "file_size"
        case lastModified = "last_modified"
    }
}
