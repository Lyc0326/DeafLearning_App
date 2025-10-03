//
//  Viseme.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

import SwiftUI

struct VisemeFace: View {
    let visemes: [Viseme]
    let currentVisemeId: Int
    let isPlaying: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            
            Image(visemeImageName(for: currentVisemeId))
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
                .background(Color.gray.opacity(0.1))
                .shadow(radius: 5)
                .opacity(isPlaying ? 1.0 : 0.8)
                .animation(.easeInOut(duration: 0.3), value: isPlaying)
        }
    }
    
    private func visemeImageName(for id: Int) -> String {
        if id == 0 {
            return "viseme-id-1" // 默認使用 id-1 作為靜默狀態
        }
        return "viseme-id-\(id)"
    }
}

#Preview {
    VisemeFace(visemes: MyData.threePigStoryData[0].viseme, currentVisemeId: 1, isPlaying: false)
}
