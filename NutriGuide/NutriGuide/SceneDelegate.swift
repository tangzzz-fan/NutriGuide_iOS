//
//  SceneDelegate.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import UIKit
import SwiftUI
import SwiftyBeaver

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var appCoordinator: AppCoordinator?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // 创建窗口
        window = UIWindow(windowScene: windowScene)
        
        // 初始化主协调器
        appCoordinator = DIContainer.shared.forceResolve(AppCoordinator.self)
        
        // 设置根视图控制器
        let contentView = AppRootView()
        let hostingController = UIHostingController(rootView: contentView)
        
        window?.rootViewController = hostingController
        window?.makeKeyAndVisible()
        
        // 启动应用
        appCoordinator?.start()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        appCoordinator?.onDestroy()
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        appCoordinator?.onAppear()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        appCoordinator?.onDisappear()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // 可以在这里刷新数据或恢复状态
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // 保存数据或暂停操作
    }


}

