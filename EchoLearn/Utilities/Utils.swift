//
//  Utils.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/22.
//

import SwiftUI

func generateColor(wordInfo: WordInfo) -> Color {
    if wordInfo.level.contains("基礎") {
        return Color.green
    } else if wordInfo.level.contains("進階") {
        return Color.blue
    } else if wordInfo.level.contains("精熟") {
        return .sunsetClay
    }
    
    return Color.white
}

func generateColor(level: String) -> Color {
    if level.contains("基礎") {
        return Color.green
    } else if level.contains("進階") {
        return Color.blue
    } else if level.contains("精熟") {
        return Color.purple
    }
    
    return Color.white
}

func generateColorByLevel(level: String) -> Color {
    switch level {
    case Level.level1.rawValue:
        return Color.green.opacity(0.3)
    case Level.level1s.rawValue:
        return Color.green.opacity(0.4)
    case Level.level2.rawValue:
        return Color.green.opacity(0.5)
    case Level.level2s.rawValue:
        return Color.green.opacity(0.6)
    case Level.level3.rawValue:
        return Color.green.opacity(0.7)
    case Level.level3s.rawValue:
        return Color.green.opacity(0.8)
    case Level.level4.rawValue:
        return Color.blue.opacity(0.3)
    case Level.level4s.rawValue:
        return Color.blue.opacity(0.4)
    case Level.level5.rawValue:
        return Color.blue.opacity(0.5)
    case Level.level6.rawValue:
        return colorType.F6A77A
    case Level.level7.rawValue:
        return colorType.E7724F
    default:
        return colorType.random()
    }
}

func GetAllWordInfo() -> [WordInfo] {
    guard let url = Bundle.main.url(forResource: "words", withExtension: "json") else {
        print("❌ 找不到 words.json 檔案")
        return []
    }
    
    do {
        let data = try Data(contentsOf: url)
        let jsonDict = try JSONSerialization.jsonObject(with: data) as? [String: [String: Any]]
        
        guard let wordsDict = jsonDict else {
            print("❌ JSON 格式錯誤：無法解析為字典")
            return []
        }
        
        var wordInfos: [WordInfo] = []
        var completeCount = 0
        
        for (word, wordData) in wordsDict {
            // 從 JSON 中提取必要的欄位
            guard let level = wordData["level"] as? String,
                  let category = wordData["category"] as? String,
                  let pronunciation = wordData["pronunciation"] as? String,
                  let frequency = wordData["frequency"] as? String else {
                print("❌ 缺少必要欄位：word: \(word)")
                continue
            }
            
            // 創建 WordInfo 實例，startPos 和 endPos 設為 0
            let wordInfo = WordInfo(word: word,
                                    level: level,
                                    category: category,
                                    pronunciation: pronunciation,
                                    frequency: frequency,
                                    startPos: 0,
                                    endPos: 0,
                                    complete: completeCount <= 1000 ? true : false) // 隨機設定 complete 屬性
            completeCount += 1
            
            wordInfos.append(wordInfo)
        }
        
        print("✅ 成功載入 \(wordInfos.count) 個單字")
        return wordInfos
        
    } catch {
        print("❌ 讀取 words.json 時發生錯誤：\(error.localizedDescription)")
        return []
    }
}
