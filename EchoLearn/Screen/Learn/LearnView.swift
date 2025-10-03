//
//  LearnView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct LearnView: View {
    var body: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            NavigationLink {
                VocabularyIntroView()
            } label: {
                HomeButton(buttonData: MyData.vocabularyButton, leftOrRight: nil)
            }
        }
    }
}

#Preview {
    NavigationStack {
        LearnView()
    }
}
