//
//  DataBindingProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 数据绑定协议

/// 数据绑定协议
protocol DataBindable {
    associatedtype DataType
    var data: DataType? { get set }
    func bind(data: DataType)
}

/// 响应式数据协议
protocol ReactiveDataProvider {
    associatedtype DataType
    var dataPublisher: AnyPublisher<DataType, Never> { get }
}