//
//  GenerateStoryView.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/6/16.
//

import SwiftUI

struct GenerateStoryView: View {
    // MARK: - State Properties
    @State private var selectedCharacter: StoryMaterial?
    @State private var selectedBackground: StoryMaterial?
    @State private var characterIsExpanded = false
    @State private var backgroundIsExpanded = false
    @State private var isGenerating = false
    @State private var generatedStory: [String]?
    @State private var storyName: String = ""
    @State private var errorMessage: String?
    @State private var navigateToEdit = false
    @State private var showTransition = false
    
    
    private let backendService = BackendService.shared
    
    var body: some View {
        ZStack {
            if navigateToEdit,
               let generatedStory = generatedStory {
                EditStoryView(
                    storySentences: generatedStory,
                    storyName: storyName
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else {
                mainContentView
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
            
            // 轉場動畫覆蓋層
            if showTransition {
                transitionOverlay
            }
        }
        .animation(.easeInOut(duration: 0.6), value: navigateToEdit)
        .animation(.easeInOut(duration: 0.3), value: showTransition)
    }
    
    private var mainContentView: some View {
        ZStack {
            colorType.FCE9C9.ignoresSafeArea()
            
            VStack(spacing: 50) {
                titleView
                errorView
                selectionArea
                generateButton
            }
            .padding(30)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

// MARK: - Selection Section Component
struct SelectionSection: View {
    let title: String
    let selectedItem: StoryMaterial?
    let isExpanded: Bool
    let items: [StoryMaterial]
    let isFlipping: Bool
    let onExpand: () -> Void
    let onSelect: (StoryMaterial) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            if isExpanded {
                expandedView
            } else {
                collapsedView
            }
            
            Text(title)
                .font(.title)
                .fontWeight(.semibold)
        }
    }
    
    private var expandedView: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 15) {
                ForEach(items, id: \.name) { item in
                    CharacterCard(
                        character: item,
                        isSelected: selectedItem?.name == item.name,
                        isFlipping: isFlipping
                    ) {
                        onSelect(item)
                    }
                }
            }
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.7)
        .padding()
    }
    
    private var collapsedView: some View {
        CharacterCard(
            character: selectedItem,
            isSelected: true,
            showBack: selectedItem == nil,
            isFlipping: isFlipping,
            onTap: onExpand
        )
        .frame(width: 225, height: 400)
    }
}

// MARK: - Character Card Component
struct CharacterCard: View {
    let character: StoryMaterial?
    let isSelected: Bool
    var showBack: Bool = false
    var isFlipping: Bool = false
    let onTap: () -> Void
    
    @State private var flipped: Bool = false
    @State private var flashcardRotation: Double = 0
    @State private var contentRotation: Double = 0
    @State private var flipTimer: Timer?
    
    var body: some View {
        ZStack {
            if flipped {
                cardBackView
            } else {
                cardFrontView
            }
        }
        .rotation3DEffect(.degrees(contentRotation), axis: (x: 0, y: 1, z: 0))
        .frame(width: 225, height: 400)
        .onTapGesture {
            handleTap()
        }
        .rotation3DEffect(.degrees(flashcardRotation), axis: (x: 0, y: 1, z: 0))
        .onAppear {
            setupInitialState()
        }
        .onChange(of: isFlipping) { newValue in
            if newValue {
                startContinuousFlipping()
            } else {
                stopContinuousFlipping()
            }
        }
        .onDisappear {
            stopContinuousFlipping()
        }
    }
    
    // MARK: - Private Methods
    private func setupInitialState() {
        if showBack {
            flipped = true
            flashcardRotation = 180
            contentRotation = 180
        } else {
            flipped = false
            flashcardRotation = 0
            contentRotation = 0
        }
        
        if isFlipping {
            startContinuousFlipping()
        }
    }
    
    private func handleTap() {
        if !isFlipping {
            onTap()
        }
    }
    
    private func flipFlashcard() {
        let animationTime = 0.5
        withAnimation(Animation.linear(duration: animationTime)) {
            flashcardRotation += 180
        }
        
        withAnimation(Animation.linear(duration: 0.001).delay(animationTime / 2)) {
            contentRotation += 180
            flipped.toggle()
        }
    }
    
    private func startContinuousFlipping() {
        flipTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            flipFlashcard()
        }
    }
    
    private func stopContinuousFlipping() {
        flipTimer?.invalidate()
        flipTimer = nil
        
        let targetFlipped = showBack
        let targetFlashcardRotation = targetFlipped ? 180.0 : 0.0
        let targetContentRotation = targetFlipped ? 180.0 : 0.0
        
        withAnimation(.easeOut(duration: 0.5)) {
            flipped = targetFlipped
            flashcardRotation = targetFlashcardRotation
            contentRotation = targetContentRotation
        }
    }
}

// MARK: - Story Generation
extension GenerateStoryView {
    private func generateStory() {
        guard let selectedCharacter = selectedCharacter,
              let selectedBackground = selectedBackground else {
            return
        }
        
        isGenerating = true
        errorMessage = nil
        
        Task {
            do {
                let generateStoryMaterial = GenerateStoryMaterial(
                    selectCharacter: selectedCharacter,
                    selectBackground: selectedBackground
                )
                
                let response = try await backendService.generateStory(generateStoryMaterial: generateStoryMaterial)
                
                await MainActor.run {
                    if response.success {
                        generatedStory = response.storySentences
                        storyName = response.storyName
                        isGenerating = false
                        
                        // 延遲切換頁面讓卡片翻轉動畫完成
                        showTransition = true
                        // 顯示轉場動畫
                        
                        // 延遲切換頁面
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            navigateToEdit = true
                            
                            // 頁面切換後隱藏轉場動畫
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                showTransition = false
                            }
                        }
                    } else {
                        errorMessage = response.message
                        isGenerating = false
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "網路連接失敗，請檢查網路連接後重試"
                    isGenerating = false
                }
            }
        }
    }
}

// MARK: - View Components
extension GenerateStoryView {
    private var titleView: some View {
        Text("創造屬於你自己的故事吧～")
            .font(.system(size: 50, weight: .bold))
    }
    
    @ViewBuilder
    private var errorView: some View {
        if let errorMessage = errorMessage {
            Text(errorMessage)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.red)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
        }
    }
    
    private var selectionArea: some View {
        HStack {
            Spacer()
            
            SelectionSection(
                title: selectedCharacter?.name ?? "選擇故事角色",
                selectedItem: selectedCharacter,
                isExpanded: characterIsExpanded,
                items: MyData.storyCharacters,
                isFlipping: isGenerating,
                onExpand: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        characterIsExpanded = true
                        backgroundIsExpanded = false
                    }
                },
                onSelect: { character in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        selectedCharacter = character
                        characterIsExpanded = false
                        backgroundIsExpanded = false
                    }
                }
            )
            
            Spacer()
            
            SelectionSection(
                title: selectedBackground?.name ?? "選擇故事背景",
                selectedItem: selectedBackground,
                isExpanded: backgroundIsExpanded,
                items: MyData.storyBackground,
                isFlipping: isGenerating,
                onExpand: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        backgroundIsExpanded = true
                        characterIsExpanded = false
                    }
                },
                onSelect: { background in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        selectedBackground = background
                        backgroundIsExpanded = false
                        characterIsExpanded = false
                    }
                }
            )
            
            Spacer()
        }
    }
    
    private var generateButton: some View {
        GenerateButton(
            isEnabled: selectedCharacter != nil && selectedBackground != nil,
            isGenerating: isGenerating,
            action: generateStory
        )
    }
    
    private var transitionOverlay: some View {
        ZStack {
            // 背景漸變
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.cyan.opacity(0.8),
                    Color.blue.opacity(0.8),
                    Color.purple.opacity(0.8),
                    Color.pink.opacity(0.8)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // 魔法效果
                ZStack {
                    ForEach(0..<8, id: \.self) { index in
                        Circle()
                            .fill(Color.white.opacity(0.6))
                            .frame(width: 12, height: 12)
                            .offset(
                                x: cos(Double(index) * .pi / 4) * 60,
                                y: sin(Double(index) * .pi / 4) * 60
                            )
                            .animation(
                                Animation.easeInOut(duration: 1.0)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.1),
                                value: showTransition
                            )
                    }
                    
                    Image(systemName: "sparkles")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(showTransition ? 360 : 0))
                        .animation(
                            Animation.linear(duration: 2.0).repeatForever(autoreverses: false),
                            value: showTransition
                        )
                }
                
                Text("正在跳轉到編輯頁面...")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .opacity(showTransition ? 1.0 : 0.0)
                    .scaleEffect(showTransition ? 1.0 : 0.8)
                    .animation(
                        Animation.easeOut(duration: 0.5).delay(0.2),
                        value: showTransition
                    )
            }
        }
        .transition(.opacity)
    }
}

// MARK: - Generate Button Component
struct GenerateButton: View {
    let isEnabled: Bool
    let isGenerating: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                iconView
                textView
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 20)
            .background(backgroundGradient)
            .cornerRadius(20)
            .shadow(color: .blue.opacity(0.3), radius: 20, x: 0, y: 10)
        }
        .disabled(isGenerating || !isEnabled)
        .opacity(isEnabled ? 1.0 : 0.7)
    }
    
    private var iconView: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                        center: .center,
                        startRadius: 10,
                        endRadius: 30
                    )
                )
                .frame(width: 55, height: 55)
            
            if isGenerating {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .frame(width: 55, height: 55)
            } else {
                Image(systemName: "wand.and.sparkles.inverse")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 55, height: 55)
                    .foregroundStyle(.white)
            }
        }
    }
    
    private var textView: some View {
        Text(isGenerating ? "正在生成..." : "開始生成")
            .font(.system(size: 45, weight: .bold))
            .foregroundStyle(.white)
    }
    
    private var backgroundGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.cyan,
                Color.blue,
                Color.purple,
                Color.pink
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

#Preview {
    GenerateStoryView()
}

// MARK: - CharacterCard View Components
extension CharacterCard {
    private var cardFrontView: some View {
        ZStack {
            cardContainer
            if let character = character {
                characterContent(character: character)
            } else {
                emptyCardContent
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
    
    private var cardBackView: some View {
        ZStack {
            cardContainer
            backCardContent
        }
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
    
    private var cardContainer: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(Color.white)
            .shadow(color: isSelected ? .blue.opacity(0.3) : .gray.opacity(0.2), radius: 8)
    }
    
    private var emptyCardContent: some View {
        Image("cardBackground")
            .resizable()
            .scaledToFill()
            .frame(width: 225, height: 400)
            .clipped()
    }
    
    private var backCardContent: some View {
        Image("cardBackground")
            .resizable()
            .scaledToFill()
            .frame(width: 225, height: 400)
            .clipped()
    }
    
    private func characterContent(character: StoryMaterial) -> some View {
        ZStack {
            Image(character.imageName)
                .resizable()
                .scaledToFill()
            
            VStack {
                Text(character.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black.opacity(0.6))
                    )
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                Text(character.description)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(4)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.black.opacity(0.6))
                    )
            }
            .padding(20)
        }
    }
}