//
//  VocabularyIntroViewModel.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/24.
//

import SwiftUI
import Foundation

@MainActor
class VocabularyIntroViewModel: ObservableObject {
    @Published var allWordInfo: [WordInfo] = []
    @Published var filterWords: [WordInfo] = []
    
    var availableLevels: [String] {
        return [Level.level1.rawValue, Level.level1s.rawValue, Level.level2.rawValue, Level.level2s.rawValue, Level.level3.rawValue, Level.level3s.rawValue, Level.level4.rawValue, Level.level4s.rawValue, Level.level5.rawValue, Level.level6.rawValue, Level.level7.rawValue]
    }
    
    var availableCategories: [String] {
        return Set(allWordInfo.map { $0.category }).sorted()
    }
    
    init() {
        allWordInfo = GetAllWordInfo()
    }
    
    func filterWordByLevel(selectedLevel: String) -> [WordInfo] {
        return allWordInfo.filter{ $0.level == selectedLevel}
    }
    
    func filterWordByCategory(selectedCategory: String) -> [WordInfo] {
        return allWordInfo.filter { $0.category == selectedCategory }
    }
    
    func filterWordByFavorite() -> [WordInfo] {
        return []
    }
}
