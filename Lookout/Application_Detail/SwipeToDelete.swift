//
//  SwipeToDelete.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//
import SwiftUI

/// Wraps a row so swiping it to the left reveals a red Delete button.
struct SwipeToDelete<Content: View>: View {
    let onDelete: () -> Void
    @ViewBuilder let content: Content
    
    private let buttonWidth: CGFloat = 80
    
    @State private var offset: CGFloat = 0
    @State private var isOpen = false
    
    var body: some View {
        ZStack(alignment: .trailing) {
            Button(role: .destructive) {
                onDelete()
                // snap the row shut again, in case the delete was cancelled (e.g. in a confirmation dialog)
                withAnimation(.easeOut(duration: 0.2)) {
                    isOpen = false
                    offset = 0
                }
            } label: {
                Text("Delete")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: buttonWidth)
                    .frame(maxHeight: .infinity)
                    .background(Color.red)
            }
            
            content
                .background(Color(.systemBackground))
                .offset(x: offset)
                // simultaneous so vertical scrolling in the list still works
                .simultaneousGesture(
                    DragGesture(minimumDistance: 15)
                        .onChanged { value in
                            guard abs(value.translation.width) > abs(value.translation.height) else { return }
                            let start: CGFloat = isOpen ? -buttonWidth : 0
                            offset = min(0, max(-buttonWidth, start + value.translation.width))
                        }
                        .onEnded { _ in
                            withAnimation(.easeOut(duration: 0.2)) {
                                isOpen = offset < -buttonWidth / 2
                                offset = isOpen ? -buttonWidth : 0
                            }
                        }
                )
        }
        .clipped()
    }
}
