//
//  View+Extensions.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI
import Combine

// MARK: - ViewProtocol 默认实现

extension ViewProtocol {
    
    // 默认生命周期实现
    func onAppear() {
        // 子类可重写
    }
    
    func onDisappear() {
        // 子类可重写
    }
    
    func onDestroy() {
        // 子类可重写
    }
    
    // 默认错误处理实现
    func clearError() {
        // 默认实现
    }
}

// MARK: - 标准视图容器

/// 标准视图容器，提供统一的错误处理和加载状态
struct StandardView<Content: View, ViewModelType: StandardViewModel>: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: ViewModelType
    let content: () -> Content
    
    // MARK: - State
    
    @State private var hasAppeared = false
    
    // MARK: - Error State
    
    var errorMessage: String? {
        get { viewModel.errorMessage }
        set { /* 只读计算属性 */ }
    }
    
    var hasError: Bool {
        return viewModel.hasError
    }
    
    // MARK: - Initialization
    
    init(viewModel: ViewModelType, @ViewBuilder content: @escaping () -> Content) {
        self.viewModel = viewModel
        self.content = content
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            content()
                .onAppear {
                    if !hasAppeared {
                        hasAppeared = true
                        onAppear()
                        viewModel.onAppear()
                    }
                }
                .onDisappear {
                    onDisappear()
                    viewModel.onDisappear()
                }
                .alert("错误", isPresented: .constant(hasError)) {
                    Button("确定") {
                        clearError()
                    }
                } message: {
                    Text(errorMessage ?? "未知错误")
                }
            
            // 加载指示器
            if viewModel.isLoading {
                LoadingView()
            }
        }
    }
    
    // MARK: - ErrorStateManageable
    
    func clearError() {
        viewModel.clearError()
    }
}

// MARK: - 加载视图 (LoadingView已在SwiftUI+Extensions.swift中定义)

// MARK: - 状态视图

/// 通用状态视图组件
struct StateView<LoadedContent: View, EmptyContent: View, ErrorContent: View>: View {
    let state: ViewModelState
    let loadedContent: () -> LoadedContent
    let emptyContent: () -> EmptyContent
    let errorContent: (String) -> ErrorContent
    
    init(state: ViewModelState,
         @ViewBuilder loadedContent: @escaping () -> LoadedContent,
         @ViewBuilder emptyContent: @escaping () -> EmptyContent,
         @ViewBuilder errorContent: @escaping (String) -> ErrorContent) {
        self.state = state
        self.loadedContent = loadedContent
        self.emptyContent = emptyContent
        self.errorContent = errorContent
    }
    
    var body: some View {
        Group {
            switch state {
            case .idle, .loaded:
                loadedContent()
            case .loading:
                LoadingView()
            case .empty:
                emptyContent()
            case .error(let message):
                errorContent(message)
            }
        }
    }
}

// MARK: - 默认状态视图

extension StateView where EmptyContent == DefaultEmptyView, ErrorContent == DefaultErrorView {
    init(state: ViewModelState, @ViewBuilder loadedContent: @escaping () -> LoadedContent) {
        self.init(
            state: state,
            loadedContent: loadedContent,
            emptyContent: { DefaultEmptyView() },
            errorContent: { message in DefaultErrorView(message: message) }
        )
    }
}

struct DefaultEmptyView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("暂无数据")
                .font(.title2)
                .foregroundColor(.gray)
            
            Text("请稍后再试或刷新页面")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct DefaultErrorView: View {
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("出错了")
                .font(.title2)
                .foregroundColor(.primary)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - 导航容器视图

/// 导航容器视图
struct NavigationContainerView<Content: View>: View {
    let title: String?
    let content: Content
    let showBackButton: Bool
    let onBackTapped: (() -> Void)?
    
    init(title: String? = nil,
         showBackButton: Bool = false,
         onBackTapped: (() -> Void)? = nil,
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.showBackButton = showBackButton
        self.onBackTapped = onBackTapped
        self.content = content()
    }
    
    var body: some View {
        NavigationView {
            content
                .navigationTitle(title ?? "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if showBackButton {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { onBackTapped?() }) {
                                Image(systemName: "chevron.left")
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                }
        }
    }
}