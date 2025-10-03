//
//  EditStoryView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/24.
//

import SwiftUI

struct EditStoryView: View {
    @State var storySentences: [String]
    @State var storyName: String
    @State private var editingIndex: Int? = nil
    @State private var editingText: String = ""
    @State private var isEditingTitle: Bool = false
    @State private var shouldFocusNewSentence: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    
    // 計算是否有任何編輯狀態
    private var isAnyEditing: Bool {
        return editingIndex != nil || isEditingTitle
    }
    
    init(storySentences: [String], storyName: String = "我的故事") {
        self._storySentences = State(initialValue: storySentences)
        self._storyName = State(initialValue: storyName)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 30) {
                        titleSection
                        storyContentSection(availableHeight: geometry.size.height)
                        actionButtons
                        
                        // 添加額外的空白空間，當鍵盤顯示時提供滾動空間
                        Spacer(minLength: keyboardHeight > 0 ? keyboardHeight + 50 : 0)
                    }
                    .padding(30)
                    .padding(.bottom, keyboardHeight > 0 ? keyboardHeight : 0)
                }
                .background(colorType.FCE9C9.ignoresSafeArea())
                .onTapGesture {
                    // 點擊空白區域取消編輯
                    if editingIndex != nil {
                        cancelEditing()
                    }
                    if isEditingTitle {
                        isEditingTitle = false
                    }
                }
                .onChange(of: shouldFocusNewSentence) { _ in
                    if shouldFocusNewSentence {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            if let lastIndex = storySentences.indices.last {
                                startEditing(index: lastIndex, text: "")
                                // 滾動到新添加的句子
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    proxy.scrollTo("sentence_\(lastIndex)", anchor: .center)
                                }
                            }
                            shouldFocusNewSentence = false
                        }
                    }
                }
                .onChange(of: editingIndex) { newValue in
                    if let index = newValue {
                        // 當開始編輯某個句子時，滾動到該句子
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                proxy.scrollTo("sentence_\(index)", anchor: .center)
                            }
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
                    if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            keyboardHeight = keyboardFrame.height
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                    withAnimation(.easeInOut(duration: 0.3)) {
                        keyboardHeight = 0
                    }
                }
            }
        }
    }
}

// MARK: - View Components
extension EditStoryView {
    private var titleSection: some View {
        VStack(spacing: 15) {
            HStack {
                Text("故事標題")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(colorType.E7724F)
                
                Spacer()
            }
            
            if isEditingTitle {
                TextField("輸入故事名稱", text: $storyName)
                    .font(.system(size: 28, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.blue, lineWidth: 2)
                    )
                    .onSubmit {
                        isEditingTitle = false
                    }
                    .onTapGesture {
                        // 防止點擊時退出編輯
                    }
            } else {
                Text(storyName.isEmpty ? "點擊編輯標題" : storyName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(storyName.isEmpty ? .gray : colorType._258165)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.5))
                    .cornerRadius(8)
                    .onTapGesture {
                        // 確保不能同時編輯標題和內容
                        if editingIndex != nil {
                            cancelEditing()
                        }
                        isEditingTitle = true
                    }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.9))
                .shadow(color: .gray.opacity(0.3), radius: 5)
        )
        .onTapGesture {
            if isEditingTitle {
                isEditingTitle = false
            }
        }
    }
    
    private func storyContentSection(availableHeight: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("故事內容")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(colorType.E7724F)
                
                Spacer()
                
                if storySentences.isEmpty {
                    Text("點擊 + 添加第一句")
                        .font(.title3)
                        .foregroundColor(.gray)
                } else {
                    Text("點擊編輯 • 左滑刪除")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                
                Button(action: addNewSentence) {
                    Image(systemName: "plus.circle.fill")
                        .font(.headline)
                        .foregroundColor(colorType.E7724F)
                }
            }
            .padding(.horizontal)
            
            List {
                ForEach(Array(storySentences.enumerated()), id: \.offset) { index, sentence in
                    todoListRow(index: index, sentence: sentence)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 2, leading: 0, bottom: 2, trailing: 0))
                        .id("sentence_\(index)") // 添加 ID 用於滾動定位
                }
            }
            .listStyle(PlainListStyle())
            .scrollContentBackground(.hidden)
            .frame(height: calculateListHeight(availableHeight: availableHeight))
            .animation(.easeInOut(duration: 0.3), value: isAnyEditing)
            .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
            .padding()
        }
        .padding(.top, 20)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.9))
                .shadow(color: .gray.opacity(0.3), radius: 5)
        )
    }
    
    // 計算 List 的動態高度
    private func calculateListHeight(availableHeight: CGFloat) -> CGFloat {
        let baseHeight = availableHeight * 0.4 // 基礎高度為屏幕的 40%
        let maxExpandedHeight = availableHeight * 0.6 // 最大展開高度為屏幕的 60%
        let minCollapsedHeight: CGFloat = 200 // 編輯時的最小高度
        
        if keyboardHeight > 0 && isAnyEditing {
            // 鍵盤顯示且正在編輯時，使用最小高度
            return minCollapsedHeight
        } else if isAnyEditing {
            // 正在編輯但鍵盤未顯示時，使用中等高度
            return min(baseHeight, CGFloat(storySentences.count) * 80 + 100)
        } else {
            // 非編輯狀態時，展開到最大
            return min(maxExpandedHeight, max(baseHeight, CGFloat(storySentences.count) * 80 + 100))
        }
    }
    
    private func todoListRow(index: Int, sentence: String) -> some View {
        HStack(spacing: 12) {
            // 序號
            Text("\(index + 1)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(colorType.E7724F)
                .frame(width: 30, alignment: .center)
                .background(
                    Circle()
                        .fill(colorType.E7724F.opacity(0.1))
                        .frame(width: 30, height: 30)
                )
            
            // 內容區域
            if editingIndex == index {
                TextField("編輯內容", text: $editingText, axis: .vertical)
                    .font(.title3)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.blue, lineWidth: 2)
                    )
                    .lineLimit(2...5)
                    .onSubmit {
                        saveSentenceEdit(at: index)
                    }
            } else {
                Text(sentence)
                    .font(.title3)
                    .foregroundStyle(colorType._258165)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.5))
                    .cornerRadius(8)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // 確保不能同時編輯標題和內容
                        if isEditingTitle {
                            isEditingTitle = false
                        }
                        startEditing(index: index, text: sentence)
                    }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(editingIndex == index ? Color.blue.opacity(0.1) : Color.clear)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                deleteSentence(at: index)
            } label: {
                Label("刪除", systemImage: "trash")
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 20) {
            Button("重新生成") {
                // TODO: 重新生成故事
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [.orange, .red],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(10)
            .font(.title3)
            .fontWeight(.semibold)
            
            Button("生成影片") {
                // TODO: 導航到練習頁面
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [.green, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(10)
            .font(.title3)
            .fontWeight(.semibold)
        }
    }
}

// MARK: - Editing Functions
extension EditStoryView {
    private func startEditing(index: Int, text: String) {
        editingIndex = index
        editingText = text
    }
    
    private func saveSentenceEdit(at index: Int) {
        if !editingText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            storySentences[index] = editingText.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        cancelEditing()
    }
    
    private func cancelEditing() {
        editingIndex = nil
        editingText = ""
    }
    
    private func addNewSentence() {
        // 取消當前所有編輯狀態
        if editingIndex != nil {
            cancelEditing()
        }
        if isEditingTitle {
            isEditingTitle = false
        }
        
        storySentences.append("點擊編輯新句子...")
        shouldFocusNewSentence = true
    }
    
    private func deleteSentence(at index: Int) {
        guard storySentences.count > 1 else { return } // 至少保留一句
        
        if editingIndex == index {
            cancelEditing()
        } else if let currentEditingIndex = editingIndex, currentEditingIndex > index {
            editingIndex = currentEditingIndex - 1
        }
        
        storySentences.remove(at: index)
    }
}

#Preview {
    EditStoryView(storySentences: [
        "這是第一句故事。",
        "這是第二句故事。",
        "這是第三句故事。",
        "這是第四句故事。",
        "這是第五句故事。"
    ], storyName: "我的故事")
}
