//
//  LoginView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI
import Combine

struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel
    private let coordinator: AuthCoordinator?
        
    init(coordinator: AuthCoordinator?) {
        self.coordinator = coordinator
        self._viewModel = StateObject(wrappedValue: LoginViewModel(
            userService: DIContainer.shared.forceResolve(UserServiceProtocol.self),
            coordinator: coordinator
        ))
    }
    
    var body: some View {
        StandardView(viewModel: viewModel) {
            contentView
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }
    
    private var contentView: some View {
        VStack(spacing: 24) {
            // Logo
            logoSection
            
            // 登录表单
            loginFormSection
            
            // 登录按钮
            loginButtonSection
            
            // 快速登录
            quickLoginSection
            
            // 注册链接
            registerSection
            
            Spacer()
        }
        .padding(24)
        .background(Color(.systemBackground))
    }
    
    private var logoSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "leaf.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("膳食指南家")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("健康生活从这里开始")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 40)
    }
    
    private var loginFormSection: some View {
        VStack(spacing: 16) {
            // 登录方式选择
            Picker("登录方式", selection: $viewModel.loginMethod) {
                ForEach(LoginMethod.allCases, id: \.self) { method in
                    Text(method.localizedName).tag(method)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            
            // 用户名/邮箱/手机号输入框
            TextField(
                getIdentifierPlaceholder(),
                text: $viewModel.identifier
            )
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .keyboardType(getKeyboardType())
            .autocapitalization(.none)
            .disableAutocorrection(true)
            
            // 根据登录方式显示不同的输入框
            if viewModel.loginMethod == .sms {
                // SMS验证码输入和发送按钮
                HStack {
                    TextField("请输入验证码", text: $viewModel.smsCode)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                    
                    Button(action: {
                        viewModel.sendSmsCode()
                    }) {
                        if viewModel.isSendingSms {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else if viewModel.smsCountdown > 0 {
                            Text("\(viewModel.smsCountdown)s")
                                .foregroundColor(.gray)
                        } else {
                            Text("发送验证码")
                                .foregroundColor(.white)
                        }
                    }
                    .frame(width: 100, height: 36)
                    .background(viewModel.smsCountdown > 0 ? Color.gray : Color.blue)
                    .cornerRadius(8)
                    .disabled(viewModel.isSendingSms || viewModel.smsCountdown > 0 || viewModel.identifier.isEmpty)
                }
                
                // SMS登录提示
                Text("开发模式下可使用万能验证码：123456")
                    .font(.caption)
                    .foregroundColor(.orange)
                    .multilineTextAlignment(.center)
            } else {
                // 密码输入框
                SecureField("密码", text: $viewModel.password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            // 记住我选项
            HStack {
                Button(action: {
                    viewModel.rememberMe.toggle()
                }) {
                    HStack {
                        Image(systemName: viewModel.rememberMe ? "checkmark.square.fill" : "square")
                            .foregroundColor(viewModel.rememberMe ? .blue : .gray)
                        Text("记住我")
                            .foregroundColor(.primary)
                    }
                }
                
                Spacer()
                
                Button("忘记密码?") {
                    // TODO: 实现忘记密码功能
                }
                .foregroundColor(.blue)
                .font(.footnote)
            }
        }
    }
    
    private var loginButtonSection: some View {
        Button(action: {
            viewModel.login()
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                }
                
                Text(viewModel.isLoading ? "登录中..." : "登录")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.green, .blue]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(Constants.UI.cornerRadius)
        }
        .disabled(!viewModel.canLogin)
        .opacity(!viewModel.canLogin ? 0.6 : 1.0)
    }
    
    private var quickLoginSection: some View {
        VStack(spacing: 12) {
            Text("快速体验")
                .font(.footnote)
                .foregroundColor(.secondary)
            
            Button(action: {
                viewModel.quickLogin()
            }) {
                Text("使用演示账户登录")
                    .font(.footnote)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
            .disabled(viewModel.isLoading)
            
            #if DEBUG
            // 开发模式下显示调试信息
            VStack(spacing: 8) {
                Text("开发者信息")
                    .font(.caption)
                    .foregroundColor(.orange)
                
                Text("当前测试账户：\(viewModel.identifier)")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                Text("后端地址：http://localhost:3000")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                if viewModel.hasError {
                    Text("提示：如果出现'用户不存在'错误，请检查后端数据库或联系后端开发者")
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
            }
            .padding(.top, 8)
            #endif
        }
    }
    
    private var registerSection: some View {
        HStack {
            Text("还没有账户?")
                .foregroundColor(.secondary)
            
            Button("立即注册") {
                viewModel.showRegister()
            }
            .foregroundColor(.blue)
            .fontWeight(.semibold)
        }
        .font(.footnote)
    }
    
    // MARK: - Helper Methods
    
    private func getIdentifierPlaceholder() -> String {
        switch viewModel.loginMethod {
        case .email:
            return "邮箱地址"
        case .phone, .sms:
            return "手机号码"
        }
    }
    
    private func getKeyboardType() -> UIKeyboardType {
        switch viewModel.loginMethod {
        case .email:
            return .emailAddress
        case .phone, .sms:
            return .phonePad
        }
    }
}

// MARK: - Preview
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(coordinator: nil)
    }
}