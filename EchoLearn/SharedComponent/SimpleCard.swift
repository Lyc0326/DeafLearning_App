//
//  SimpleCard.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/17.
//

import SwiftUI

struct SimpleCard: View {
    let icon: String
    let title: String
    let level: wordLevel
    
    var body: some View {
        HStack {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
            
            Spacer()
            
            Text(title)
                .foregroundStyle(Color.white)
                .font(.system(size: 40, weight: .semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 30)
        .background(background(wordLevel: level))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .frame(width: 350, height: 150)
        .shadow(radius: 10)
    }
    
    private func background(wordLevel: wordLevel) -> Color {
        switch wordLevel {
        case .beginner:
            return colorType._49A07A.opacity(0.8)
        case .intermediate:
            return colorType.F5945E.opacity(0.8)
        case .advanced:
            return colorType.E7724F.opacity(0.8)
        }
    }
}

#Preview {
    HStack {
        SimpleCard(icon: ButtonIcon.candyHouse, title: "糖果屋", level: .beginner)
        SimpleCard(icon: ButtonIcon.candyHouse, title: "糖果屋", level: .intermediate)
        SimpleCard(icon: ButtonIcon.candyHouse, title: "糖果屋", level: .advanced)
    }
}
