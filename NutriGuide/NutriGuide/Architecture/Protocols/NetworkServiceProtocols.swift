//
//  NetworkServiceProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 网络服务协议

/// 网络配置协议
protocol NetworkConfigurable {
    var baseURL: String { get }
    var timeout: TimeInterval { get }
    var headers: [String: String] { get }
}

/// 网络服务协议
protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError>
    func request(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError>
}

/// API服务协议
protocol APIServiceProtocol {
    func execute<T: Decodable>(_ request: APIRequest<T>) -> AnyPublisher<T, NetworkError>
}