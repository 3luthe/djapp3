//
//  VSlider.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import SwiftUI

// Vertical Slider Component
struct VSlider: View {
    @Binding var value: Float
    let range: ClosedRange<Float>
    let accentColor: Color
    
    @State private var isDragging = false
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Track
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 8)
                
                // Progress
                RoundedRectangle(cornerRadius: 4)
                    .fill(accentColor)
                    .frame(width: 8, height: progressHeight(for: geometry.size.height))
                
                // Thumb
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .offset(y: -thumbOffset(for: geometry.size.height))
                    .opacity(isDragging ? 1.0 : 0.8)
                    .scaleEffect(isDragging ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: isDragging)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { dragValue in
                        if !isDragging {
                            isDragging = true
                        }
                        
                        let newValue = range.upperBound - Float(dragValue.location.y / geometry.size.height) * (range.upperBound - range.lowerBound)
                        let clampedValue = max(range.lowerBound, min(range.upperBound, newValue))
                        
                        withAnimation(.interactiveSpring()) {
                            value = clampedValue
                        }
                    }
                    .onEnded { _ in
                        withAnimation(.easeOut(duration: 0.2)) {
                            isDragging = false
                        }
                    }
            )
        }
    }
    
    private func progressHeight(for totalHeight: CGFloat) -> CGFloat {
        let progress = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
        return totalHeight * progress
    }
    
    private func thumbOffset(for totalHeight: CGFloat) -> CGFloat {
        let progress = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
        return totalHeight * progress - 8
    }
}

#Preview {
    VStack {
        VSlider(
            value: .constant(0.5),
            range: 0...1,
            accentColor: .blue
        )
        .frame(width: 40, height: 120)
        
        Text("Volume: 50%")
            .font(.caption)
    }
    .padding()
    .background(Color.black)
}
