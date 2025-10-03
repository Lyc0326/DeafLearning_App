//
//  ScenarioView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct ScenarioView: View {
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("情境模擬")
                    .font(.system(size: 50, weight: .bold))
                
                HStack(alignment: .top, spacing: 30) {
                    ForEach([wordLevel.beginner, wordLevel.intermediate, wordLevel.advanced], id: \.self) { level in
                        VStack {
                            Text("\(level.rawValue)")
                            .font(.system(size: 35, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding(.bottom, 20)
                            
                            ScrollView(showsIndicators: false) {
                                LevelColumn(level: level, stories: storiesForLevel(level))
                            }
                        }
                    }
                }
                .padding(.horizontal, 50)
            }
        }
    }
    
    private func storiesForLevel(_ level: wordLevel) -> [storyOrScenario] {
        return MyData.scenarios.filter { $0.level == level }
    }
}

#Preview {
    ScenarioView()
}
