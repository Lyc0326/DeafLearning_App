//
//  AllVocabularyView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/23.
//

import SwiftUI

struct AllVocabularyView: View {
    let name: String
    var wordInfo: [WordInfo]
    @State var sort: Bool = false
    @State var filterState: FilterState = .all
    
    enum FilterState {
        case all
        case complete
        case incomplete
    }
    
    // 計算過濾後的單字列表
    var filteredWordInfo: [WordInfo] {
        var filtered: [WordInfo]
        
        // 先過濾
        switch filterState {
        case .all:
            filtered = wordInfo
        case .complete:
            filtered = wordInfo.filter { $0.complete == true }
        case .incomplete:
            filtered = wordInfo.filter { $0.complete != true }
        }
        
        // 再排序
        if sort {
            filtered = filtered.sorted { first, second in
                let firstComplete = first.complete ?? false
                let secondComplete = second.complete ?? false
                return !firstComplete && secondComplete
            }
        }
        
        return filtered
    }
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            VStack {
                // 單字列表
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                    ], spacing: 15) {
                        ForEach(filteredWordInfo, id: \.word) { word in
                            SingleVocabularyView(wordInfo: word)
                        }
                    }
                    .padding()
                }
            }
            .padding()
            .navigationTitle(name)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 10) {
                        Button {
                            switch filterState {
                            case .all:
                                filterState = .complete
                            case .complete:
                                filterState = .incomplete
                            case .incomplete:
                                filterState = .all
                            }
                        } label: {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                                .resizable()
                                .frame(width: 30, height: 30)
                                .foregroundColor(filterState == .all ? .gray : .blue)
                        }
                        Button {
                            sort.toggle()
                        } label: {
                            Image(systemName: sort ? "arrow.down" : "arrow.up.arrow.down")
                                .resizable()
                                .frame(width: 30, height: 30)
                                .foregroundColor(sort ? .blue : .gray)
                        }
                    }
                }
            }
        }
    }
}

struct SingleVocabularyView: View {
    let wordInfo: WordInfo
    
    var body: some View {
        NavigationLink {
            VocabularyView(wordInfo: wordInfo)
        } label: {
            VStack(spacing: 8) {
                Text(wordInfo.word)
                    .font(.largeTitle)
                Text(wordInfo.pronunciation)
            }
            .foregroundStyle(.black)
            .padding()
            .frame(width: 250, height: 100)
            .background(generateColor(wordInfo: wordInfo).opacity(0.3))
            .cornerRadius(10)
            .overlay {
                if let complete = wordInfo.complete, complete {
                    ZStack {
                        Color.black.opacity(0.3)
                            .cornerRadius(10)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
    }
}

#Preview {
    SingleVocabularyView(wordInfo: WordInfo(
        word: "堅定",
        level: "精熟 第5級",
        category: "個人資料",
        pronunciation: "ㄐㄧㄢ / ㄉㄧㄥˋ / jiān dìng",
        frequency: "28 / 37",
        startPos: 0,
        endPos: 0,
        complete: true))
}

struct FilterButtonRow: View {
    let title: String
    let options: [String]
    @Binding var selection: String
    let color: Color
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                ForEach(options, id: \.self) { option in
                    Button(action: {
                        selection = option
                    }) {
                        Text(option)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(selection == option ? color : Color.gray.opacity(0.2))
                            .foregroundColor(selection == option ? .white : .primary)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    NavigationStack {
        AllVocabularyView(name: "進階 第4*級",wordInfo: GetAllWordInfo().filter { $0.level == "進階 第4*級" })
    }
}
