//
//  HomeButton.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/19.
//

import SwiftUI

struct HomeButton: View {
    let buttonData: ButtonData
    let leftOrRight: Bool?
    var body: some View {
        HStack(alignment: .center, spacing: 25) {
            Image(buttonData.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
            
            VStack(alignment: .center, spacing: 20) {
                Text(buttonData.title)
//                    .foregroundStyle(leftOrRight == nil ? Color.black.opacity(0.8) : (leftOrRight! ? Color("HomeLeftText") : Color("HomeRightText")))
                    .foregroundStyle(.black)
                    .font(.system(size: 35, weight: .semibold))
                
                Text(buttonData.description)
                    .foregroundStyle(Color.black.opacity(0.8))
                    .font(.title2)
                    .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, 5)
        }
        .padding(15)
        .frame(width: 425, height: 225)
        .background(leftOrRight == nil ? buttonData.color : (leftOrRight! ? Color("HomeCardLeft"): Color("HomeCardRight")))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
    }
}

#Preview {
    HomeButton(buttonData: MyData.scenarioButton, leftOrRight: nil)
}


/**
 HStack(alignment: .center, spacing: 25) {
     Image(buttonData.icon)
         .resizable()
         .scaledToFit()
         .frame(width: 100, height: 100)
     
     VStack(alignment: .center, spacing: 20) {
         Text(buttonData.title)
             .foregroundStyle(leftOrRight == nil ? Color.black.opacity(0.8) : (leftOrRight! ? Color("HomeLeftText") : Color("HomeRightText")))
             .font(.system(size: 35, weight: .semibold))
         
         Text(buttonData.description)
             .foregroundStyle(Color.black.opacity(0.8))
             .font(.title2)
             .multilineTextAlignment(.leading)
     }
     .padding(.horizontal, 5)
 }
 */
