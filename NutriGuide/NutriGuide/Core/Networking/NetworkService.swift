//
//  NetworkService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import Moya
import Alamofire

// MARK: - Token Provider Protocol

protocol TokenProviderProtocol: AnyObject {
    func getValidAccessToken() -> AnyPublisher<String?, NetworkError>
    func clearToken()
}

final class NetworkService: NetworkServiceProtocol {
    private let provider: MoyaProvider<APIEndpoint>
    private let config: NetworkConfigurable
    private weak var tokenProvider: TokenProviderProtocol?
    
    init(config: NetworkConfigurable) {
        self.config = config
        
        // 创建 Alamofire Session
        let session = Session()
        
        self.provider = MoyaProvider<APIEndpoint>(
            session: session,
            plugins: [
                NetworkLoggerPlugin()
            ]
        )
    }
    
    // 设置Token提供者（用于解决循环依赖）
    func setTokenProvider(_ tokenProvider: TokenProviderProtocol) {
        self.tokenProvider = tokenProvider
    }
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError> {
        // 对于不需要认证的接口，直接进行请求
        if !endpoint.requiresAuthentication {
            return executeRequest(endpoint)
        }
        
        // 需要认证的接口，先获取有效Token
        guard let tokenProvider = tokenProvider else {
            return Fail(error: NetworkError.unauthorized)
                .eraseToAnyPublisher()
        }
        
        return tokenProvider.getValidAccessToken()
            .flatMap { [weak self] accessToken -> AnyPublisher<T, NetworkError> in
                guard let self = self else {
                    return Fail(error: NetworkError.unknown(NSError(domain: "NetworkService", code: -1)))
                        .eraseToAnyPublisher()
                }
                
                // 如果没有有效Token，返回401错误
                guard accessToken != nil else {
                    return Fail(error: NetworkError.unauthorized)
                        .eraseToAnyPublisher()
                }
                
                return self.executeRequest(endpoint)
            }
            .eraseToAnyPublisher()
    }
    
    private func executeRequest<T: Decodable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError> {
        return Future { promise in
            self.provider.request(endpoint) { result in
                switch result {
                case .success(let response):
                    // 首先检查HTTP状态码
                    let statusCode = response.statusCode
                    
                    switch statusCode {
                    case 200...299:
                        // 成功状态码，尝试解析数据
                        do {
                            // 显示详细的网络响应信息（根据用户调试偏好）
                            #if DEBUG
                            print("[NetworkService] API响应成功: \(endpoint.path)")
                            print("[NetworkService] 状态码: \(statusCode)")
                            if let responseString = String(data: response.data, encoding: .utf8) {
                                print("[NetworkService] 响应数据: \(responseString)")
                            }
                            #endif
                            
                            // 先尝试解析为APIResponse格式（匹配后端ResponseDto）
                            let apiResponse = try JSONDecoder.apiDecoder.decode(APIResponse<T>.self, from: response.data)
                            if apiResponse.success, let data = apiResponse.data {
                                #if DEBUG
                                print("[NetworkService] APIResponse解析成功")
                                #endif
                                promise(.success(data))
                            } else {
                                #if DEBUG
                                print("[NetworkService] APIResponse解析失败: success=\(apiResponse.success), message=\(apiResponse.message ?? "N/A")")
                                #endif
                                promise(.failure(NetworkError.serverError(statusCode, apiResponse.message)))
                            }
                        } catch {
                            // 如果无法解析为APIResponse，尝试直接解析为目标类型
                            do {
                                #if DEBUG
                                print("[NetworkService] APIResponse解析失败，尝试直接解析: \(error.localizedDescription)")
                                #endif
                                let directData = try JSONDecoder.apiDecoder.decode(T.self, from: response.data)
                                #if DEBUG
                                print("[NetworkService] 直接解析成功")
                                #endif
                                promise(.success(directData))
                            } catch {
                                // 如果两种解析都失败，返回解析错误
                                #if DEBUG
                                print("[NetworkService] 所有解析尝试都失败")
                                print("[NetworkService] 解析错误: \(error)")
                                print("[NetworkService] 目标类型: \(T.self)")
                                if let responseString = String(data: response.data, encoding: .utf8) {
                                    print("[NetworkService] 原始响应: \(responseString)")
                                }
                                
                                // 尝试分析具体的解析错误
                                if let decodingError = error as? DecodingError {
                                    switch decodingError {
                                    case .keyNotFound(let key, let context):
                                        print("[NetworkService] 缺少关键字段: \(key.stringValue) at \(context.codingPath)")
                                    case .typeMismatch(let type, let context):
                                        print("[NetworkService] 类型不匹配: 期望 \(type) at \(context.codingPath)")
                                    case .valueNotFound(let type, let context):
                                        print("[NetworkService] 值不存在: \(type) at \(context.codingPath)")
                                    case .dataCorrupted(let context):
                                        print("[NetworkService] 数据损坏: \(context)")
                                    @unknown default:
                                        print("[NetworkService] 未知解析错误: \(decodingError)")
                                    }
                                }
                                #endif
                                promise(.failure(NetworkError.decodingError(error)))
                            }
                        }
                    case 401:
                        // Token已过期或无效，清理本地Token
                        self.tokenProvider?.clearToken()
                        promise(.failure(NetworkError.unauthorized))
                    case 403:
                        promise(.failure(NetworkError.forbidden))
                    case 404:
                        promise(.failure(NetworkError.notFound))
                    case 500...599:
                        // 尝试解析错误消息
                        let errorMessage = try? JSONSerialization.jsonObject(with: response.data) as? [String: Any]
                        let message = errorMessage?["message"] as? String
                        promise(.failure(NetworkError.serverError(statusCode, message)))
                    default:
                        promise(.failure(NetworkError.serverError(statusCode, "HTTP状态码：\(statusCode)")))
                    }
                case .failure(let error):
                    // 处理网络层错误
                    if let moyaError = error as? MoyaError {
                        switch moyaError {
                        case .underlying(let nsError, _):
                            if (nsError as NSError).code == NSURLErrorTimedOut {
                                promise(.failure(NetworkError.timeout))
                            } else if (nsError as NSError).code == NSURLErrorNetworkConnectionLost {
                                promise(.failure(NetworkError.connectionLost))
                            } else {
                                promise(.failure(NetworkError.networkError(nsError)))
                            }
                        default:
                            promise(.failure(NetworkError.networkError(error)))
                        }
                    } else {
                        promise(.failure(NetworkError.networkError(error)))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func request(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError> {
        // 对于不需要认证的接口，直接进行请求
        if !endpoint.requiresAuthentication {
            return executeDataRequest(endpoint)
        }
        
        // 需要认证的接口，先获取有效Token
        guard let tokenProvider = tokenProvider else {
            return Fail(error: NetworkError.unauthorized)
                .eraseToAnyPublisher()
        }
        
        return tokenProvider.getValidAccessToken()
            .flatMap { [weak self] accessToken -> AnyPublisher<Data, NetworkError> in
                guard let self = self else {
                    return Fail(error: NetworkError.unknown(NSError(domain: "NetworkService", code: -1)))
                        .eraseToAnyPublisher()
                }
                
                // 如果没有有效Token，返回401错误
                guard accessToken != nil else {
                    return Fail(error: NetworkError.unauthorized)
                        .eraseToAnyPublisher()
                }
                
                return self.executeDataRequest(endpoint)
            }
            .eraseToAnyPublisher()
    }
    
    private func executeDataRequest(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError> {
        return Future { promise in
            self.provider.request(endpoint) { result in
                switch result {
                case .success(let response):
                    let statusCode = response.statusCode
                    
                    switch statusCode {
                    case 200...299:
                        promise(.success(response.data))
                    case 401:
                        // Token已过期或无效，清理本地Token
                        self.tokenProvider?.clearToken()
                        promise(.failure(NetworkError.unauthorized))
                    case 403:
                        promise(.failure(NetworkError.forbidden))
                    case 404:
                        promise(.failure(NetworkError.notFound))
                    default:
                        promise(.failure(NetworkError.serverError(statusCode, "HTTP状态码：\(statusCode)")))
                    }
                case .failure(let error):
                    if let moyaError = error as? MoyaError {
                        switch moyaError {
                        case .underlying(let nsError, _):
                            if (nsError as NSError).code == NSURLErrorTimedOut {
                                promise(.failure(NetworkError.timeout))
                            } else if (nsError as NSError).code == NSURLErrorNetworkConnectionLost {
                                promise(.failure(NetworkError.connectionLost))
                            } else {
                                promise(.failure(NetworkError.networkError(nsError)))
                            }
                        default:
                            promise(.failure(NetworkError.networkError(error)))
                        }
                    } else {
                        promise(.failure(NetworkError.networkError(error)))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

final class APIService: APIServiceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    func execute<T: Decodable>(_ request: APIRequest<T>) -> AnyPublisher<T, NetworkError> {
        return networkService.request(request.endpoint)
    }
}

struct APIRequest<T: Decodable> {
    let endpoint: APIEndpoint
}

extension JSONDecoder {
    static let apiDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        
        // 配置日期解析策略，支持多种ISO 8601格式
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            #if DEBUG
            print("[JSONDecoder] 尝试解析日期: \(dateString)")
            #endif
            
            // 优化的日期格式解析器
            let formatters: [(DateFormatter) -> Void] = [
                // 1. 带毫秒的ISO 8601格式: 2025-09-02T07:14:09.208Z
                { formatter in
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
                    formatter.timeZone = TimeZone(abbreviation: "UTC")
                },
                // 2. 不带毫秒的ISO 8601格式: 2025-09-02T07:14:09Z
                { formatter in
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'"
                    formatter.timeZone = TimeZone(abbreviation: "UTC")
                },
                // 3. 带时区偏移的格式: 2025-09-02T07:14:09+00:00
                { formatter in
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
                },
                // 4. 带毫秒和时区偏移的格式: 2025-09-02T07:14:09.208+00:00
                { formatter in
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZZZZZ"
                }
            ]
            
            for formatterConfig in formatters {
                let formatter = DateFormatter()
                formatterConfig(formatter)
                if let date = formatter.date(from: dateString) {
                    #if DEBUG
                    print("[JSONDecoder] 日期解析成功: \(dateString) -> \(date)")
                    #endif
                    return date
                }
            }
            
            // 如果都失败了，尝试使用iOS 10+的ISO8601DateFormatter
            if #available(iOS 10.0, macOS 10.12, watchOS 3.0, tvOS 10.0, *) {
                let iso8601Formatter = ISO8601DateFormatter()
                
                // 尝试带毫秒的格式
                iso8601Formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                if let date = iso8601Formatter.date(from: dateString) {
                    #if DEBUG
                    print("[JSONDecoder] ISO8601日期解析成功(带毫秒): \(dateString) -> \(date)")
                    #endif
                    return date
                }
                
                // 尝试不带毫秒的格式
                iso8601Formatter.formatOptions = [.withInternetDateTime]
                if let date = iso8601Formatter.date(from: dateString) {
                    #if DEBUG
                    print("[JSONDecoder] ISO8601日期解析成功(不带毫秒): \(dateString) -> \(date)")
                    #endif
                    return date
                }
            }
            
            #if DEBUG
            print("[JSONDecoder] 日期解析失败: \(dateString)")
            #endif
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "无法解析日期格式: \(dateString)，支持的格式包括ISO 8601标准格式")
        }
        
        return decoder
    }()
}