//
//  Env.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

enum wordLevel: String {
    case beginner = "初級（詞彙1000）"
    case intermediate = "中級（詞彙1500）"
    case advanced = "高級（詞彙2000）"
}

enum ButtonIcon {
    static let homeLearn = "HomeLearn"
    static let homeScenario = "HomeScenario"
    static let homeStory = "HomeStory"
    static let homeTalk = "HomeTalk"
    static let storyClassic = "StoryClassic"
    static let storyGenerate = "StoryGenerate"
    
    // story icons
    static let candyHouse = "CandyHouse"
    static let cityMouse = "CityMouse"
    static let frogPrince = "FrogPrince"
    static let glassShoes = "GlassShoes"
    static let grandmother = "Grandmother"
    static let littleRedRidingHood = "LittleRedRidingHood"
    static let rockSoup = "RockSoup"
    static let threeGoldHair = "ThreeGoldHair"
    static let threePig = "ThreePig"
    
    // scenarios icon
    static let school = "school"
    static let family = "family"
    static let comment = "comment"
    static let muscle = "muscle"
    static let personality = "personality"
    static let emotional = "emotional"
    static let weather = "weather"
    static let traffic = "traffic"
    static let interest = "interest"
    
    // vocabulary icon
    static let vocabulary = "Vocabulary"
}

enum colorType {
    static let F6A77A = Color("CoralBlush")
    static let _258165 = Color("DeepJungleGreen")
    static let CCE3B6 = Color("MintMeadow")
    static let FCE9C9 = Color("PeachSoufflé")
    static let D1E1AC = Color("SoftPistachio")
    static let E7724F = Color("SunsetClay")
    static let FFE9C7 = Color("VanillaCream")
    static let _49A07A = Color("VerdantTeal")
    static let F5945E = Color("F5945E")
    
    static func random() -> Color {
        let colors = [
            F6A77A,
            _258165,
            CCE3B6,
            D1E1AC,
            E7724F,
            _49A07A,
            F5945E,
        ]
        return colors.randomElement() ?? F6A77A
    }
}

enum Level: String {
    case level1 = "基礎 第1級"
    case level1s = "基礎 第1*級"
    case level2 = "基礎 第2級"
    case level2s = "基礎 第2*級"
    case level3 = "基礎 第3級"
    case level3s = "基礎 第3*級"
    case level4 = "進階 第4級"
    case level4s = "進階 第4*級"
    case level5 = "進階 第5級"
    case level6 = "精熟 第6級"
    case level7 = "精熟 第7級"
}

public extension Color {
    static func random() -> Color {
        Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1)
        )
    }
}
