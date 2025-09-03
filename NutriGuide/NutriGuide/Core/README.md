# Core目录说明

## 概述

Core目录包含应用的核心功能模块，包括网络层、服务层、存储层、依赖注入等核心组件。

## 目录结构

```
Core/
├── DependencyInjection/        # 依赖注入相关
│   └── DIContainer.swift         # 依赖注入容器实现
├── Extensions/                 # 扩展定义
│   ├── Date+Extensions.swift     # 日期扩展
│   └── String+Extensions.swift   # 字符串扩展
├── Networking/                 # 网络层
│   ├── APIEndpoint.swift         # API端点定义
│   ├── APIService.swift          # API服务实现
│   ├── NetworkConfig.swift       # 网络配置
│   └── NetworkService.swift      # 网络服务实现
├── Services/                   # 服务层
│   ├── User/                   # 用户相关服务
│   │   └── UserService.swift     # 用户服务实现
│   ├── Nutrition/              # 营养相关服务
│   │   └── NutritionService.swift # 营养服务实现
│   ├── Recommendation/         # 推荐相关服务
│   │   └── RecommendationService.swift # 推荐服务实现
│   ├── TokenManager.swift      # Token管理服务
│   └── SERVICE_ORGANIZATION_RULES.md # 服务层组织规则
├── Storage/                    # 存储层
│   ├── CacheStorage.swift        # 缓存存储实现
│   ├── KeychainStorage.swift     # Keychain安全存储实现
│   └── UserDefaultsStorage.swift # 用户偏好存储实现
└── README.md                   # 本说明文档
```

## 组织原则

### 依赖注入 (DependencyInjection)
- 使用Swinject实现依赖注入
- 所有依赖都在DIContainer.swift中注册
- 支持单例和瞬态依赖

### 网络层 (Networking)
- APIEndpoint.swift: 定义所有API端点
- NetworkConfig.swift: 网络配置，如基础URL、超时时间等
- NetworkService.swift: 底层网络请求实现
- APIService.swift: 高级API服务，处理请求和响应

### 服务层 (Services)
- 按业务领域组织，每个领域有独立的目录
- 每个服务实现对应的协议（定义在Architecture/Protocols目录中）
- 遵循SOLID原则，特别是单一职责原则
- 服务之间通过协议依赖，而非具体实现

### 存储层 (Storage)
- CacheStorage.swift: 基于NSCache的内存缓存实现
- KeychainStorage.swift: 基于Keychain的安全存储实现
- UserDefaultsStorage.swift: 基于UserDefaults的用户偏好存储实现

## ViewModel组织

ViewModel类已移至Architecture/MVVMC/ViewModels目录中，按功能模块组织：

```
Architecture/MVVMC/ViewModels/
├── AuthViewModel.swift      # 认证相关ViewModel
├── MainViewModel.swift      # 主界面相关ViewModel
└── ...
```

## 依赖关系

```
ViewModels → Services → Networking → Storage
     ↓           ↓          ↓          ↓
Architecture/   Core/     Core/     Core/
Protocols/    Services/  Networking/ Storage/
```

所有依赖都通过协议进行，确保松耦合和可测试性。

## 添加新功能的指导原则

1. **网络层**: 在APIEndpoint.swift中添加新的API端点，如果需要新的网络配置，在NetworkConfig.swift中添加
2. **服务层**: 根据业务领域在相应的目录中添加新服务，或创建新的业务领域目录
3. **存储层**: 根据存储需求选择合适的存储方式（UserDefaults、Keychain、Cache）
4. **依赖注入**: 在DIContainer.swift中注册新的依赖
5. **ViewModel**: 在Architecture/MVVMC/ViewModels目录中添加新的ViewModel