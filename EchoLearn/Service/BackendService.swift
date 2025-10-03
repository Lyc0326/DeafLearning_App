//
//  BackendService.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import Foundation

// MARK: - Backend Service
class BackendService: ObservableObject {
    static let shared = BackendService()
    
    private let baseURL = "http://140.134.25.53:8000"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Text Segmentation
    func segmentText(_ text: String) async throws -> SegmentationResponse {
        guard let url = URL(string: "\(baseURL)/segment") else {
            throw BackendError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let jsonBody = try JSONEncoder().encode(["text": text])
        request.httpBody = jsonBody
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw BackendError.invalidResponse
        }
        
        return try JSONDecoder().decode(SegmentationResponse.self, from: data)
    }
    
    // MARK: - Viseme Data and Audio Generation
    func generateVisemeData(referenceText: String) async throws -> VisemeResponse {
        guard let url = URL(string: "\(baseURL)/pronunciation/visemeDataWithAudio") else {
            throw BackendError.invalidURL
        }
    
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let pronunciationGenerate = PronunciationGenerate(
            referenceText: referenceText,
            audioTemplate: ""
        )
        request.httpBody = try JSONEncoder().encode(pronunciationGenerate)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw BackendError.invalidResponse
        }

        return try JSONDecoder().decode(VisemeResponse.self, from: data)
    }
    
    // MARK: - Pronunciation Feedback
    func getPronunciationFeedback(audioData: Data, referenceText: String) async throws -> PronunciationAssessment {
        let url = URL(string: "\(baseURL)/pronunciation/feedback")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add reference_text field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"reference_text\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(referenceText)\r\n".data(using: .utf8)!)
        
        // Add audio_file field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"audio_file\"; filename=\"audio.wav\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200 else {
            throw BackendError.invalidResponse
        }
        
        return try JSONDecoder().decode(PronunciationAssessment.self, from: data)
    }
    
    // MARK: - Generate Story
    func generateStory(generateStoryMaterial: GenerateStoryMaterial) async throws -> StoryGenerationResponse {
        guard let url = URL(string: "\(baseURL)/story/generate") else {
            throw BackendError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "character": generateStoryMaterial.selectCharacter.name,
            "characterDescription": generateStoryMaterial.selectCharacter.description,
            "background": generateStoryMaterial.selectBackground.name,
            "backgroundDescription": generateStoryMaterial.selectBackground.description
        ]
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            throw BackendError.decodingError(error)
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw BackendError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw BackendError.invalidResponse
            }
            
            return try JSONDecoder().decode(StoryGenerationResponse.self, from: data)
        } catch let error as DecodingError {
            throw BackendError.decodingError(error)
        } catch {
            throw BackendError.networkError(error)
        }
    }
    
    //MARK: - Get Story Video from S3
    func getStoryVideo(storyName: String) async throws -> StoryVideoResponse {
        guard let encodedStoryName = storyName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
            let url = URL(string: "\(baseURL)/video/search/\(encodedStoryName)") else {
            throw BackendError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw BackendError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw BackendError.invalidResponse
            }
            
            return try JSONDecoder().decode(StoryVideoResponse.self, from: data)
        } catch let error as DecodingError {
            throw BackendError.decodingError(error)
        } catch {
            throw BackendError.networkError(error)
        }
    }
    
    func getStoryAvatar(storyName: String) async throws -> StoryVideoResponse {
        guard let encodedStoryName = storyName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
            let url = URL(string: "\(baseURL)/video/search/story_avatar/\(encodedStoryName)") else {
            throw BackendError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw BackendError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw BackendError.invalidResponse
            }
            
            return try JSONDecoder().decode(StoryVideoResponse.self, from: data)
        } catch let error as DecodingError {
            throw BackendError.decodingError(error)
        } catch {
            throw BackendError.networkError(error)
        }
    }
    
    //MARK: - Get Vocabulary Video from S3
    func getVocabularyVideo(name: String) async throws -> S3VideoSearchResponse {
        guard let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
            let url = URL(string: "\(baseURL)/video/search/vocabulary/\(encodedName)") else {
            throw BackendError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw BackendError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw BackendError.invalidResponse
            }
            
            return try JSONDecoder().decode(S3VideoSearchResponse.self, from: data)
        } catch let error as DecodingError {
            throw BackendError.decodingError(error)
        } catch {
            throw BackendError.networkError(error)
        }
    }
    
    //MARK: - Generate Story Video
    func generateStoryVideo() async throws {
        
    }
}

// MARK: - Error Handling
enum BackendError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "無效的 URL"
        case .invalidResponse:
            return "伺服器回應無效"
        case .networkError(let error):
            return "網路錯誤: \(error.localizedDescription)"
        case .decodingError(let error):
            return "資料解析錯誤: \(error.localizedDescription)"
        }
    }
}
