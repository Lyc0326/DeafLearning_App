//
//  VocabularyIntroView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/24.
//

import SwiftUI

struct VocabularyIntroView: View {
    @StateObject private var viewModel = VocabularyIntroViewModel()
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading ,spacing: 30) {
                    Text("收藏字詞")
                        .font(.largeTitle)
                        .bold()
                    VocabularyCard(title: "收藏字詞", heart: true, wordInfo: viewModel.filterWordByFavorite())
                    
                    Divider()
                    
                    Text("按照等級排列")
                        .font(.largeTitle)
                        .bold()
                    
                    ScrollView(.horizontal) {
                        HStack(spacing: 20) {
                            ForEach(viewModel.availableLevels, id: \.self) {level in
                                VocabularyCard(title: level, wordInfo: viewModel.filterWordByLevel(selectedLevel: level))
                            }
                        }
                    }
                    
                    Divider()
                    
                    Text("按照類別排列")
                        .font(.largeTitle)
                        .bold()
                    ScrollView(.horizontal) {
                        HStack(spacing: 20) {
                            ForEach(viewModel.availableCategories.reversed(), id: \.self) { category in
                                VocabularyCard(title: category, wordInfo: viewModel.filterWordByCategory(selectedCategory: category))
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 50)
            .padding(.top, 30)
            .buttonStyle(PlainButtonStyle())
        }
    }
}

struct VocabularyCard: View {
    let title: String
    var heart: Bool? = false
    var wordInfo: [WordInfo]
    
    var body: some View {
        NavigationLink {
            AllVocabularyView(name: title, wordInfo: wordInfo)
        } label: {
            VStack(spacing: 30) {
                if let heart = heart, heart {
                    HStack(spacing: 10) {
                        Image(systemName: "bookmark.fill")
                            .font(.largeTitle)
                            .foregroundStyle(colorType._258165)
                    }
                } else {
                    Text(title)
                        .font(.largeTitle)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                }
                
                Text("\(countComplete()) / \(wordInfo.count)")
                    .font(.title)
                    .bold()
                    .foregroundStyle(.primary)
            }
            .padding()
            .frame(width: 300, height: 200)
            .background(((heart) != nil && heart == true)  ? Color.blue.opacity(0.1) : generateColorByLevel(level: title).opacity(0.5))
            .cornerRadius(10)
            .overlay {
                if allComplete() {
                    ZStack {
                        Color.gray.opacity(0.2)
                            .cornerRadius(10)
                        
                        VStack {
                            Image(systemName: "checkmark.circle")
                                .resizable()
                                .frame(width: 65, height: 65)
                                .foregroundStyle(.green)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    }
                }
            }
        }
    }
    
    private func allComplete() -> Bool {
        return wordInfo.count == countComplete()
    }
    
    private func countComplete() -> Int {
        return wordInfo.filter { $0.complete == true }.count
    }
}

#Preview {
    VocabularyCard(title: "基礎 第1級", wordInfo: GetAllWordInfo().filter { $0.level == "基礎 第1級" })
}

#Preview {
    NavigationStack {
        VocabularyIntroView()
    }
}
