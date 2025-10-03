//
//  AudioVisualizer.swift
//  EchoLearn
//
//  Created by AI Assistant on 2025/6/23.
//

import SwiftUI

struct AudioVisualizer: View {
    let audioLevels: [Float]
    
    var body: some View {
        VStack {
            // 錄音中的音頻可視化
            HStack(alignment: .center, spacing: 3) {
                ForEach(audioLevels.indices, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.red)
                        .frame(width: 4, height: CGFloat(audioLevels[index] * 100 + 10))
                        .animation(.easeInOut(duration: 0.1), value: audioLevels[index])
                }
            }
            .frame(height: 120)
            
            HStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 12, height: 12)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: true)
                
                Text("錄音中...")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.red)
            }
            .padding(.top, 10)
        }
    }
}

#Preview {
    VStack {
        AudioVisualizer(audioLevels: Array(repeating: 0.5, count: 20))
    }
}
