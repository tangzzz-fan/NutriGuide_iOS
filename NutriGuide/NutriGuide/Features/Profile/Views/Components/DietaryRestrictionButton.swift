//
//  DietaryRestrictionButton.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct DietaryRestrictionButton: View {
    let diet: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(diet)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    isSelected ?
                    LinearGradient(
                        gradient: Gradient(colors: [.green, .blue]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        gradient: Gradient(colors: [Color(.secondarySystemBackground)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    VStack {
        DietaryRestrictionButton(diet: "素食", isSelected: true) {}
        DietaryRestrictionButton(diet: "无麸质", isSelected: false) {}
    }
    .padding()
}
