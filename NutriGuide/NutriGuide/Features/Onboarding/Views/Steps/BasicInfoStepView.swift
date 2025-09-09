//
//  BasicInfoStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct BasicInfoStepView: View {
    @ObservedObject var onboardingData: OnboardingData
    @FocusState private var focusedField: Field?
    
    enum Field: Hashable {
        case age, height, weight
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // 标题区域
                VStack(spacing: 16) {
                    Text("基本信息")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("告诉我们一些关于你的基本信息，帮助我们为你定制专属的营养方案")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // 表单区域
                VStack(spacing: 24) {
                    // 性别选择
                    GenderSelectionView(selectedGender: $onboardingData.gender)
                    
                    // 年龄选择 - 使用 Stepper 替代文本输入
                    VStack(alignment: .leading, spacing: 8) {
                        Text("年龄")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        HStack {
                            Stepper("\(onboardingData.age) 岁", value: $onboardingData.age, in: 16...100)
                                .font(.system(size: 18, weight: .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    // 身高选择 - 使用 Stepper 替代文本输入
                    VStack(alignment: .leading, spacing: 8) {
                        Text("身高")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        HStack {
                            Stepper("\(onboardingData.height) cm", value: $onboardingData.height, in: 120...220)
                                .font(.system(size: 18, weight: .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    // 体重选择 - 使用 Stepper 替代文本输入
                    VStack(alignment: .leading, spacing: 8) {
                        Text("体重")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        HStack {
                            Stepper("\(onboardingData.weight) kg", value: $onboardingData.weight, in: 30...200)
                                .font(.system(size: 18, weight: .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 50)
            }
        }
        .onTapGesture {
            focusedField = nil
        }
    }
}

// MARK: - Gender Selection View

struct GenderSelectionView: View {
    @Binding var selectedGender: String
    
    private let genders = [
        ("male", "男性", "figure.stand"),
        ("female", "女性", "figure.dress.line.vertical.figure"),
        ("other", "其他", "figure.2")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("性别")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                ForEach(genders, id: \.0) { gender in
                    GenderButton(
                        value: gender.0,
                        title: gender.1,
                        icon: gender.2,
                        isSelected: selectedGender == gender.0
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedGender = gender.0
                        }
                    }
                }
            }
        }
    }
}

struct GenderButton: View {
    let value: String
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : .primary)
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                isSelected ?
                LinearGradient(
                    gradient: Gradient(colors: [.blue, .purple]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ) :
                LinearGradient(
                    gradient: Gradient(colors: [Color(.secondarySystemBackground)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
            )
        }
    }
}

// MARK: - Number Input Field

struct NumberInputField: View {
    let title: String
    let placeholder: String
    @Binding var value: String
    let unit: String
    let range: ClosedRange<Int>
    let keyboardType: UIKeyboardType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                TextField(placeholder, text: $value)
                    .keyboardType(keyboardType)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 16))
                    .onChange(of: value) {
                        // 过滤非数字字符
                        let filtered = value.filter { "0123456789.".contains($0) }
                        if filtered != value {
                            value = filtered
                        }
                    }
                
                Text(unit)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(width: 30)
            }
            
            // 范围提示
            Text("范围：\(range.lowerBound)-\(range.upperBound) \(unit)")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    BasicInfoStepView(onboardingData: OnboardingData())
        .padding()
}
