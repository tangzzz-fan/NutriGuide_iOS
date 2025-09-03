//
//  AuthViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

final class AuthViewModel: ObservableObject, StandardViewModel, AuthViewModelProtocol {
    typealias Input = Void
    typealias Output = Void
    
    @Published var isAuthenticated = false
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    
    // StandardViewModel required properties
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    var cancellables = Set<AnyCancellable>()
    
    let userService: UserServiceProtocol
    
    init(userService: UserServiceProtocol) {
        self.userService = userService
        checkAuthenticationStatus()
    }
    
    func transform(input: Input) -> Output {
        // 这个方法在当前上下文中不需要具体实现
        return ()
    }
    
    func showErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
    
    // MARK: - Protocol Methods
    
    func onAppear() {
        // 页面出现时的逻辑
    }
    
    func onDisappear() {
        // 页面消失时的逻辑
    }
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func startLoading() {
        isLoading = true
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        if let networkError = error as? NetworkError {
            showErrorMessage(networkError.localizedDescription)
        } else {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func login(email: String, password: String) {
        startLoading()
        
        userService.login(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] user in
                    self?.isAuthenticated = true
                    print("User logged in successfully: \(user.email)")
                }
            )
            .store(in: &cancellables)
    }
    
    func register(request: RegisterRequest) {
        startLoading()
        
        userService.register(request: request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] user in
                    self?.isAuthenticated = true
                    print("User registered successfully: \(user.email)")
                }
            )
            .store(in: &cancellables)
    }
    
    func logout() {
        startLoading()
        
        userService.logout()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.isAuthenticated = false
                    print("User logged out successfully")
                }
            )
            .store(in: &cancellables)
    }
    
    private func checkAuthenticationStatus() {
        userService.isAuthenticated().sink { [weak self] isAuth in
            DispatchQueue.main.async {
                self?.isAuthenticated = isAuth
            }
        }
        .store(in: &cancellables)
    }
}