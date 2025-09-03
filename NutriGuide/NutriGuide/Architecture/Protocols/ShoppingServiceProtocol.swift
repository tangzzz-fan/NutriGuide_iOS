//
//  ShoppingServiceProtocol.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 购物服务协议

/// 购物服务协议
protocol ShoppingServiceProtocol {
    func searchProducts(query: String) -> AnyPublisher<[Product], NetworkError>
    func getProductDetails(productId: String) -> AnyPublisher<ProductDetail, NetworkError>
    func addToCart(_ item: CartItem) -> AnyPublisher<Bool, NetworkError>
    func getCart() -> AnyPublisher<Cart, NetworkError>
    func checkout(_ cart: Cart) -> AnyPublisher<Order, NetworkError>
}