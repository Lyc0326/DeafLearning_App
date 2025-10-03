//
//  SubTitleView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

import SwiftUI

struct SubTitle: View {
    let wordInfo: WordInfo
    
    var body: some View {
        NavigationLink(destination: VocabularyView(wordInfo: wordInfo)) {
            Text(wordInfo.word)
                .font(.largeTitle)
                .foregroundStyle(.black)
                .padding(1.5)
                .background(generateColor(wordInfo: wordInfo).opacity(0.3))
                .cornerRadius(5)
        }
    }
}

#Preview {
    SubTitle(wordInfo: WordInfo(
        word: "堅定",
        level: "精熟 第5級",
        category: "個人資料",
        pronunciation: "ㄐㄧㄢ / ㄉㄧㄥˋ / jiān dìng",
        frequency: "28 / 37",
        startPos: 0,
        endPos: 0,
        complete: false))
}
