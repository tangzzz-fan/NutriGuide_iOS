# 服务层组织规则

## 概述

本项目的服务层采用按功能模块细分的组织方式，遵循SOLID原则，确保每个服务类都有明确的职责。

## 目录结构

```
Services/
├── User/                    # 用户相关服务
│   └── UserService.swift      # 用户服务实现
├── Nutrition/               # 营养相关服务
│   └── NutritionService.swift # 营养服务实现
├── Recommendation/          # 推荐相关服务
│   └── RecommendationService.swift # 推荐服务实现
├── TokenManager.swift       # Token管理服务
└── SERVICE_ORGANIZATION_RULES.md # 本规则文档
```

## 组织原则

1. **单一职责原则**：每个服务类只负责一个特定的业务领域
2. **按功能分组**：将相关的服务放在同一个子目录中
3. **易于查找**：通过目录名和文件名就能知道其中包含的服务类型
4. **避免重复**：确保不会在多个地方定义相同的服务

## 命名规范

1. **服务目录**：使用业务领域名称作为目录名，如User、Nutrition、Recommendation等
2. **服务文件**：使用`服务名 + Service.swift`的命名方式，如UserService.swift
3. **服务类名**：与文件名保持一致，如UserService类放在UserService.swift文件中

## 创建新服务的指导原则

1. 当需要添加新的服务时，首先考虑它属于哪个业务领域
2. 如果现有目录中已有相关服务，应将新服务添加到相应目录中
3. 如果是全新的业务领域，应创建新的目录
4. 确保服务类名与其实现的协议名保持一致
5. 每个服务类应该只实现一个服务协议

## ViewModel组织

ViewModel类已移至Architecture/MVVMC/ViewModels目录中，按功能模块组织：

```
Architecture/MVVMC/ViewModels/
├── AuthViewModel.swift      # 认证相关ViewModel
├── MainViewModel.swift      # 主界面相关ViewModel
└── ...
```

## 依赖关系

服务类之间应通过协议进行依赖，避免直接依赖具体实现：

```swift
// 正确的做法
final class RecommendationService: RecommendationServiceProtocol {
    private let apiService: APIServiceProtocol
    private let nutritionService: NutritionServiceProtocol  // 依赖协议而非具体实现
    
    init(apiService: APIServiceProtocol, nutritionService: NutritionServiceProtocol) {
        self.apiService = apiService
        self.nutritionService = nutritionService
    }
}
```

## 服务协议

所有服务协议都定义在Architecture/Protocols目录中，按功能模块组织：
- UserServiceProtocol.swift
- NutritionServiceProtocol.swift
- RecommendationServiceProtocol.swift
- 等等...

这样确保了服务实现与服务协议的分离，便于测试和维护。