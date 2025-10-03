//
//  LevelColumn.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

import SwiftUI

struct LevelColumn: View {
    let level: wordLevel
    let stories: [storyOrScenario]
    
    var body: some View {
        VStack(spacing: 30) {
            ForEach(stories, id: \.title) { story in
                NavigationLink(destination: DetailView(storyOrScenario: story)) {
                    SimpleCard(
                        icon: story.icon,
                        title: story.title,
                        level: story.level
                    )
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ScrollView {
        LevelColumn(level: .beginner, stories: MyData.story)
    }
}
