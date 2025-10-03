//
//  ClassicStoryView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct ClassicStoryView: View {
    let storyData: [storyOrScenario] = MyData.story
    
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("經典故事")
                    .font(.system(size: 50, weight: .bold))
                
                HStack(alignment: .top, spacing: 30) {
                    ForEach([wordLevel.beginner, wordLevel.intermediate, wordLevel.advanced], id: \.self) { story in
                        VStack {
                            Text("\(story.rawValue)")
                                .font(.system(size: 35, weight: .semibold))
                                .foregroundColor(.primary)
                                .padding(.bottom, 20)
                            ScrollView(showsIndicators: false) {
                                LevelColumn(level: story, stories: storiesForLevel(story))
                            }
                        }
                    }
                }
                .padding(.horizontal, 50)
                .padding(.top, 30)
            }
        }
    }
    
    private func storiesForLevel(_ level: wordLevel) -> [storyOrScenario] {
        return storyData.filter { $0.level == level }
    }
}

#Preview {
    NavigationStack {
        ClassicStoryView()
    }
}
