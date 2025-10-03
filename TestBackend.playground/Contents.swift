import SwiftUI

struct SegmentationResponse: Codable {
    let foundWords: [WordInfo]
    
    enum CodingKeys: String, CodingKey {
        case foundWords = "found_words"
    }
}

struct WordInfo: Codable {
    let word: String
    let level: String
    let category: String
    let pronunciation: String
    let startPos: Int
    let endPos: Int

    enum CodingKeys: String, CodingKey {
        case word, level, category, pronunciation
        case startPos = "start_pos"
        case endPos = "end_pos"
    }
}

struct Viseme: Codable {
    let visemeId: Int
    let timestamp: Double

    enum CodingKeys: String, CodingKey {
        case visemeId = "viseme_id"
        case timestamp
    }
}


struct VisemeResponse: Codable {
    let visemeData: [Viseme]
    let audioBase64: String
    
    enum CodingKeys: String, CodingKey {
        case visemeData = "viseme_data"
        case audioBase64 = "audio_base64"
    }
}


struct PronunciationGenerate: Codable {
    let referenceText: String
    let audioTemplate: String?
    
    enum CodingKeys: String, CodingKey {
        case referenceText = "reference_text"
        case audioTemplate = "audio_template"
    }
}

@MainActor
class BackendService: ObservableObject {
    static let shared = BackendService()
    
    private let baseURL = "http://localhost:8000"
    private let session = URLSession.shared
    
    private init() {}
    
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
}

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

private let backendService = BackendService.shared

func test() async {
    do {
        let response = try await backendService.generateVisemeData(referenceText: "這是一段測試訊息")
        print(response.visemeData)
    } catch {
        
    }
}

await test()
