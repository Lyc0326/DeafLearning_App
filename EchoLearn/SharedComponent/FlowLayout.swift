//
//  FlowLayout.swift
//  EchoLearn
//
//  Created by 李柏霖 on 2025/7/6.
//

import SwiftUI

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var alignment: HorizontalAlignment = .center
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing,
            alignment: alignment
        )
        return result.bounds
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing,
            alignment: alignment
        )
        
        for (index, subview) in subviews.enumerated() {
            let frame = result.frames[index]
            subview.place(
                at: CGPoint(
                    x: bounds.minX + frame.minX,
                    y: bounds.minY + frame.minY
                ),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }
    
    struct FlowResult {
        var bounds = CGSize.zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: LayoutSubviews, spacing: CGFloat, alignment: HorizontalAlignment = .center) {
            var rows: [[Int]] = []
            var rowWidths: [CGFloat] = []
            var currentRow: [Int] = []
            var currentRowWidth: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            // 第一步：計算每行的子視圖和寬度
            for (index, subview) in subviews.enumerated() {
                let subviewSize = subview.sizeThatFits(.unspecified)
                
                if currentRowWidth + subviewSize.width > maxWidth && !currentRow.isEmpty {
                    // 換行
                    rows.append(currentRow)
                    rowWidths.append(currentRowWidth - spacing) // 移除最後一個間距
                    currentRow = [index]
                    currentRowWidth = subviewSize.width + spacing
                    currentY += lineHeight + spacing
                    lineHeight = subviewSize.height
                } else {
                    currentRow.append(index)
                    currentRowWidth += subviewSize.width + spacing
                    lineHeight = max(lineHeight, subviewSize.height)
                }
            }
            
            // 添加最後一行
            if !currentRow.isEmpty {
                rows.append(currentRow)
                rowWidths.append(currentRowWidth - spacing)
            }
            
            // 第二步：根據對齊方式計算每個子視圖的位置
            frames = Array(repeating: .zero, count: subviews.count)
            currentY = 0
            
            for (rowIndex, row) in rows.enumerated() {
                let rowWidth = rowWidths[rowIndex]
                var startX: CGFloat
                
                switch alignment {
                case .leading:
                    startX = 0
                case .trailing:
                    startX = maxWidth - rowWidth
                default: // .center
                    startX = (maxWidth - rowWidth) / 2
                }
                
                var currentX = startX
                var maxRowHeight: CGFloat = 0
                
                for subviewIndex in row {
                    let subview = subviews[subviewIndex]
                    let subviewSize = subview.sizeThatFits(.unspecified)
                    
                    frames[subviewIndex] = CGRect(
                        x: currentX,
                        y: currentY,
                        width: subviewSize.width,
                        height: subviewSize.height
                    )
                    
                    currentX += subviewSize.width + spacing
                    maxRowHeight = max(maxRowHeight, subviewSize.height)
                }
                
                currentY += maxRowHeight + spacing
            }
            
            bounds = CGSize(
                width: maxWidth,
                height: max(0, currentY - spacing)
            )
        }
    }
}
