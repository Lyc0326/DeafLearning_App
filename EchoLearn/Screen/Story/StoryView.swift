//
//  StoryView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct StoryView: View {
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 50) {
                Spacer()
                
                HStack(spacing: 50) {
                    NavigationLink {
                        ClassicStoryView()
                    } label: {
                        HomeButton(buttonData: MyData.classicStoryButton, leftOrRight: nil)
                    }
                    NavigationLink {
                        GenerateStoryView()
                    } label: {
                        HomeButton(buttonData: MyData.generateStoryButton, leftOrRight: nil)
                    }
                }
                .padding(.top, 50)
                .padding(.bottom, 150)
                
                Text("創建故事可以建立屬於自己的故事喔！")
                    .font(.system(size: 45, weight: .bold))
                Spacer()
            }
        }
    }
}

#Preview {
    StoryView()
}
