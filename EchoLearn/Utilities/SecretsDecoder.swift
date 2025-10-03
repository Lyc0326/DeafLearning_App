//
//  SecretsDecoder.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/8/7.
//

import Foundation

enum Secrets {
    static var OPENAI_API_KEY: String {
        guard let key = Bundle.main.infoDictionary?["OPENAI_API_KEY"] as? String else {
            fatalError("OpenAI API key not found in Check Secrets.xcconfig")
        }
        return key
    }
}
