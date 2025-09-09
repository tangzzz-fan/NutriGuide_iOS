//
//  ProfileView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @State private var showingOnboarding = false
    @State private var showingProfileEdit = false
    @State private var showingPreferencesEdit = false
    
    var body: some View {
        NavigationView {
            List {
                // 用户基本信息区域
                Section {
                    ProfileHeaderView()
                }
                
                // Profile 相关信息：基础生理信息和健康目标
                Section("基本信息 (Profile)") {
                    if profileViewModel.hasProfile {
                        ProfileInfoRow(icon: "person.fill", title: "年龄", value: "25岁")
                        ProfileInfoRow(icon: "ruler", title: "身高", value: "175cm")
                        ProfileInfoRow(icon: "scalemass", title: "体重", value: "70kg")
                        ProfileInfoRow(icon: "figure.walk", title: "活动水平", value: "中等活跃")
                        ProfileInfoRow(icon: "target", title: "健康目标", value: "保持体重")
                        ProfileInfoRow(icon: "flame", title: "基础代谢", value: "1750 kcal/天")
                        
                        // 编辑按钮
                        Button(action: { showingProfileEdit = true }) {
                            HStack {
                                Image(systemName: "pencil")
                                    .foregroundColor(.blue)
                                Text("编辑基本信息")
                                    .foregroundColor(.blue)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                        }
                    } else {
                        OnboardingPromptRow(
                            icon: "person.badge.plus",
                            title: "完善基本信息",
                            subtitle: "设置身体指标和健康目标",
                            color: .blue,
                            action: { showingOnboarding = true }
                        )
                    }
                }
                
                // Preferences 相关信息：个性化偏好设置  
                Section("饮食偏好 (Preferences)") {
                    if profileViewModel.hasPreferences {
                        ProfileInfoRow(icon: "heart.fill", title: "口味偏好", value: "微辣, 清淡")
                        ProfileInfoRow(icon: "leaf.fill", title: "饮食限制", value: "素食主义")
                        ProfileInfoRow(icon: "clock.fill", title: "烹饪时间", value: "30分钟")
                        ProfileInfoRow(icon: "star.fill", title: "烹饪技能", value: "中级")
                        ProfileInfoRow(icon: "dollarsign.circle", title: "预算水平", value: "中等")
                        ProfileInfoRow(icon: "calendar", title: "用餐时间", value: "8:00 12:00 18:00")
                        
                        // 编辑按钮
                        Button(action: { showingPreferencesEdit = true }) {
                            HStack {
                                Image(systemName: "pencil")
                                    .foregroundColor(.green)
                                Text("编辑饮食偏好")
                                    .foregroundColor(.green)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                        }
                    } else {
                        OnboardingPromptRow(
                            icon: "heart.text.square",
                            title: "设置饮食偏好",
                            subtitle: "个性化您的营养推荐",
                            color: .green,
                            action: { showingOnboarding = true }
                        )
                    }
                }
                
                // 设置选项
                Section("应用设置") {
                    SettingsRow(icon: "bell", title: "通知设置", action: {})
                    SettingsRow(icon: "lock", title: "隐私设置", action: {})
                    SettingsRow(icon: "questionmark.circle", title: "帮助与支持", action: {})
                }
                
                // 账户选项
                Section("账户管理") {
                    if !profileViewModel.hasProfile {
                        SettingsRow(icon: "person.circle", title: "完成基本信息设置", action: {
                            showingOnboarding = true
                        })
                    }
                    if !profileViewModel.hasPreferences {
                        SettingsRow(icon: "slider.horizontal.3", title: "完成饮食偏好设置", action: {
                            showingOnboarding = true  
                        })
                    }
                    SettingsRow(icon: "arrow.right.square", title: "退出登录", action: {}, isDestructive: true)
                }
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showingOnboarding) {
            OnboardingFlowView()
        }
        .sheet(isPresented: $showingProfileEdit) {
            ProfileEditView()
        }
        .sheet(isPresented: $showingPreferencesEdit) {
            PreferencesEditView()
        }
        .onAppear {
            profileViewModel.loadUserProfile()
        }
        .refreshable {
            profileViewModel.loadUserProfile()
        }
    }
}

#Preview {
    ProfileView()
}