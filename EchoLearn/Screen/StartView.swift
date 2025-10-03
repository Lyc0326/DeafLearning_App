//
//  StartView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/29.
//

import SwiftUI

struct StartView: View {
    var body: some View {
        ZStack {
            // 背景圖片]
            Image("StartImage")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea(.all)
            
            Color.white.opacity(0.2)
                .ignoresSafeArea(.all)
            
            VStack(spacing: 80) {
                
                // 「生聲」標題 - 帶邊框效果
                Text("生聲")
                    .font(.system(size: 120, weight: .black))
                    .foregroundColor(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 20)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                // 「開始」按鈕
                NavigationLink {
                    HomeView()
                } label: {
                    Text("開始")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 50)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.yellowSun)
                                .stroke(Color.black, lineWidth: 2)
                        )
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                        .padding(.top, 100)
                }
                
                // 副標題
                Text("一起來場口語練習的冒險吧！")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.3))
                    )
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
            }
            .padding(.horizontal, 40)
            .padding(.top, 150)
        }
    }
}

#Preview {
    StartView()
}
