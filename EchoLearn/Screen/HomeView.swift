//
//  HomeView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack {
            Color.vanillaCream
                .ignoresSafeArea()
            VStack(spacing: 50) {
                HStack(spacing: 50) {
                    
                    NavigationLink {
                        StoryView()
                    } label: {
                        HomeButton(buttonData: MyData.storyButton, leftOrRight: true)
                    }
                    
                    NavigationLink {
                        TalkSettingView()
                    } label: {
                        HomeButton(buttonData: MyData.talkButton, leftOrRight: false)
                    }
                }
                
                HStack(spacing: 50) {
                    
                    NavigationLink {
                        ScenarioView()
                    } label: {
                        HomeButton(buttonData: MyData.scenarioButton, leftOrRight: true)
                    }
                    
                    NavigationLink {
                        LearnView()
                    } label: {
                        HomeButton(buttonData: MyData.learnButton, leftOrRight: false)
                    }
                }
                
                Text("今天想要怎麼學習？")
                    .font(.system(size: 45, weight: .bold))
            }
            .padding(.top, 100)
        }
    }
}

#Preview {
    HomeView()
}
