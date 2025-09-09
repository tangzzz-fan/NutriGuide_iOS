//
//  SwiftUI+Extensions.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI

// MARK: - Color Extensions

extension Color {
    
    // MARK: - 主色系
    static let primaryGreen = Color(red: 76/255, green: 175/255, blue: 80/255)
    static let primaryGreenLight = Color(red: 102/255, green: 187/255, blue: 106/255)
    static let primaryGreenDark = Color(red: 56/255, green: 142/255, blue: 60/255)
    
    // MARK: - 辅助色
    static let accentOrange = Color(red: 255/255, green: 167/255, blue: 38/255)
    static let accentBlue = Color(red: 33/255, green: 150/255, blue: 243/255)
    static let accentPurple = Color(red: 156/255, green: 39/255, blue: 176/255)
    
    // MARK: - 中性色
    static let textPrimary = Color(red: 33/255, green: 33/255, blue: 33/255)
    static let textSecondary = Color(red: 97/255, green: 97/255, blue: 97/255)
    static let textTertiary = Color(red: 158/255, green: 158/255, blue: 158/255)
    
    // MARK: - 背景色
    static let backgroundPrimary = Color(red: 248/255, green: 249/255, blue: 250/255)
    static let backgroundSecondary = Color(red: 241/255, green: 243/255, blue: 244/255)
    static let backgroundCard = Color.white
    
    // MARK: - 营养素颜色
    static let caloriesColor = Color(red: 255/255, green: 87/255, blue: 34/255)
    static let proteinColor = Color(red: 76/255, green: 175/255, blue: 80/255)
    static let carbsColor = Color(red: 255/255, green: 193/255, blue: 7/255)
    static let fatColor = Color(red: 156/255, green: 39/255, blue: 176/255)
    static let fiberColor = Color(red: 121/255, green: 85/255, blue: 72/255)
    
    // MARK: - 状态颜色
    static let successColor = Color(red: 76/255, green: 175/255, blue: 80/255)
    static let warningColor = Color(red: 255/255, green: 193/255, blue: 7/255)
    static let errorColor = Color(red: 244/255, green: 67/255, blue: 54/255)
    static let infoColor = Color(red: 33/255, green: 150/255, blue: 243/255)
    
    // MARK: - 自定义初始化器
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Font Extensions

extension Font {
    
    // MARK: - App Font System
    static let appLargeTitle = Font.system(size: 34, weight: .bold, design: .default)
    static let appTitle = Font.system(size: 28, weight: .semibold, design: .default)
    static let appTitle2 = Font.system(size: 22, weight: .semibold, design: .default)
    static let appTitle3 = Font.system(size: 20, weight: .semibold, design: .default)
    static let appHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let appSubheadline = Font.system(size: 15, weight: .medium, design: .default)
    static let appBody = Font.system(size: 17, weight: .regular, design: .default)
    static let appCallout = Font.system(size: 16, weight: .regular, design: .default)
    static let appFootnote = Font.system(size: 13, weight: .regular, design: .default)
    static let appCaption = Font.system(size: 12, weight: .regular, design: .default)
    static let appCaption2 = Font.system(size: 11, weight: .regular, design: .default)
    
    // MARK: - Custom Weights
    static func appCustom(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return Font.system(size: size, weight: weight, design: .default)
    }
}

// MARK: - View Extensions

extension View {
    
    // MARK: - 卡片样式
    func cardStyle() -> some View {
        self
            .background(Color.backgroundCard)
            .cornerRadius(Constants.UI.cornerRadius)
            .shadow(
                color: Color.black.opacity(Double(Constants.UI.shadowOpacity)),
                radius: Constants.UI.shadowRadius,
                x: Constants.UI.shadowOffset.width,
                y: Constants.UI.shadowOffset.height
            )
    }
    
    func cardShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(Double(Constants.UI.shadowOpacity)),
            radius: Constants.UI.shadowRadius,
            x: Constants.UI.shadowOffset.width,
            y: Constants.UI.shadowOffset.height
        )
    }
    
    // MARK: - 边框样式
    func borderedStyle() -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                    .stroke(Color.gray.opacity(0.3), lineWidth: Constants.UI.borderWidth)
            )
    }
    
    // MARK: - 条件修饰符
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    // MARK: - 隐藏键盘
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // MARK: - 加载状态
    func loadingOverlay(_ isLoading: Bool) -> some View {
        self.overlay(
            LoadingView()
                .opacity(isLoading ? 1 : 0)
                .animation(.easeInOut(duration: 0.3), value: isLoading)
        )
    }
    
    // MARK: - 空状态
    func emptyState<Content: View>(
        isEmpty: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        self.overlay(
            Group {
                if isEmpty {
                    content()
                }
            }
        )
    }
    
    // MARK: - 错误状态
    func errorState<Content: View>(
        hasError: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        self.overlay(
            Group {
                if hasError {
                    content()
                }
            }
        )
    }
    
    // MARK: - 触觉反馈
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) -> some View {
        self.onTapGesture {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
        }
    }
    
    // MARK: - 导航栏隐藏
    func hideNavigationBar() -> some View {
        self.navigationBarHidden(true)
    }
    
    // MARK: - 安全区域填充
    func ignoreKeyboardSafeArea() -> some View {
        self.ignoresSafeArea(.keyboard)
    }
    
    // MARK: - 动画修饰符
    func bounceAnimation(trigger: Bool) -> some View {
        self
            .scaleEffect(trigger ? 1.1 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: trigger)
    }
    
    func slideUpAnimation(isVisible: Bool) -> some View {
        self
            .offset(y: isVisible ? 0 : 50)
            .opacity(isVisible ? 1 : 0)
            .animation(.easeInOut(duration: 0.5), value: isVisible)
    }
    
    func fadeInAnimation(isVisible: Bool) -> some View {
        self
            .opacity(isVisible ? 1 : 0)
            .animation(.easeInOut(duration: 0.3), value: isVisible)
    }
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appHeadline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                Group {
                    if isEnabled {
                        Color.primaryGreen
                    } else {
                        Color.gray
                    }
                }
            )
            .cornerRadius(Constants.UI.cornerRadius)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appHeadline)
            .foregroundColor(.primaryGreen)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                    .stroke(Color.primaryGreen, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct IconButtonStyle: ButtonStyle {
    var iconSize: CGFloat = 24
    var backgroundColor: Color = .clear
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: iconSize))
            .foregroundColor(.textPrimary)
            .frame(width: 44, height: 44)
            .background(backgroundColor)
            .cornerRadius(22)
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Custom Views

struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Circle()
                    .trim(from: 0, to: 0.8)
                    .stroke(Color.primaryGreen, lineWidth: 4)
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                    .animation(
                        Animation.linear(duration: 1)
                            .repeatForever(autoreverses: false),
                        value: isAnimating
                    )
                
                Text("加载中...")
                    .font(.appCallout)
                    .foregroundColor(.textSecondary)
            }
            .padding(24)
            .background(Color.backgroundCard)
            .cornerRadius(Constants.UI.cornerRadius)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.textTertiary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                
                Text(message)
                    .font(.appCallout)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(maxWidth: 200)
            }
        }
        .padding(.horizontal, 32)
    }
}

struct ProgressRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    
    private var normalizedProgress: Double {
        max(0, min(1, progress))
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: normalizedProgress)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: normalizedProgress)
        }
    }
}

// MARK: - Navigation Extensions

extension View {
    func customNavigationTitle(_ title: String) -> some View {
        self.navigationBarTitleDisplayMode(.inline)
            .navigationTitle(title)
    }
    
    func customBackButton(action: @escaping () -> Void) -> some View {
        self.navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: action) {
                        Image(systemName: Constants.SystemImages.back)
                            .foregroundColor(.textPrimary)
                    }
                }
            }
    }
}