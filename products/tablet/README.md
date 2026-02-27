# Tablet 模块说明文档

## 模块概述

Tablet 模块是平板端产品模块，提供平板专用的应用入口、页面布局和交互方式。该模块使用侧边导航栏，支持首页、运动计划、社交论坛、个人中心四个主要页面。

## 目录结构

```
products/tablet/
├── src/main/ets/
│   ├── pages/
│   │   ├── Index.ets           # 主页面（Tab 切换）
│   │   └── SplashPage.ets       # 启动页
│   ├── tabletability/
│   │   └── TabletAbility.ets    # 平板端入口 Ability
│   └── tabletbackupability/
│       └── TabletBackupAbility.ets  # 平板端备份恢复 Ability
├── Index.ets                   # 模块入口
├── build-profile.json5         # 构建配置
├── hvigorfile.ts              # Hvigor 构建脚本
├── .gitignore
└── oh-package.json5           # 依赖配置
```

## 主要功能

### 1. 入口 Ability

#### TabletAbility.ets
平板端入口 Ability，负责应用初始化和生命周期管理。

#### onCreate
```arkts
onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
  hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate')
  
  // 初始化AI建议缓存
  AppStorage.setOrCreate('aiSuggestion', 'AI正在思考中...')
  AppStorage.setOrCreate('lastSuggestionTime', 0)

  // 初始化数据库和数据
  AppStorage.setOrCreate('isDBReady', false)
  this.initData()
  
  // 初始化通知渠道
  NotificationUtil.initNotificationSlots()
}
```

#### initData
```arkts
async initData() {
  try {
    await RdbManager.getInstance().init(this.context)
    await SocialRepository.initData()
    await PlanRepository.initData()
    // 预加载数据，缓存到内存中
    await SocialRepository.getPosts()
    AppStorage.setOrCreate('isDBReady', true)
    hilog.info(DOMAIN, TAG, 'Data initialized successfully')
  } catch (err) {
    hilog.error(DOMAIN, TAG, 'Failed to initialize data: %{public}s', JSON.stringify(err) ?? '')
  }
}
```

#### onWindowStageCreate
```arkts
onWindowStageCreate(windowStage: window.WindowStage): void {
  hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate')

  // 设置全屏
  windowStage.getMainWindow().then((windowClass: window.Window) => {
    // 注册断点监听
    this.breakpointSystem.register(windowClass.getUIContext())

    // 设置沉浸式状态栏
    windowClass.setWindowLayoutFullScreen(true)

    // 获取状态栏高度
    const avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)

    AppStorage.setOrCreate('statusBarHeight', px2vp(avoidArea.topRect.height))
  })

  // 请求通知权限（必须在 WindowStage 创建后才能弹出系统授权弹窗）
  notificationManager.requestEnableNotification(this.context).then(() => {
    hilog.info(DOMAIN, TAG, 'Notification permission granted')
  }).catch((err: BusinessError) => {
    hilog.warn(DOMAIN, TAG, 'Notification permission denied or already set. Code: %{public}d', err.code)
  })

  // 加载首页
  windowStage.loadContent('pages/Index', (err) => {
    if (err.code) {
      hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '')
      return
    }
    hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.')
  })
}
```

#### onDestroy
```arkts
onDestroy(): void {
  hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy')

  // 注销断点监听
  this.breakpointSystem.unregister()
}
```

---

### 2. 主页面

#### Index.ets
主页面，使用侧边导航栏切换四个主要页面。

#### 页面结构
```arkts
Stack({ alignContent: Alignment.TopStart }) {
  // 主内容
  Row() {
    // 侧边导航栏
    SideNavBar({
      currentTab: $currentTab,
      onTabChange: (tabId: string) => {
        this.currentTab = tabId
      }
    })

    // 页面内容区域
    Column() {
      // 状态栏占位
      Row()
        .width('100%')
        .height(this.statusBarHeight)
        .backgroundColor(this.getStatusBarColor())

      // 页面内容
      Stack({ alignContent: Alignment.TopStart }) {
        if (this.currentTab === Constants.NAV_HOME) {
          HomePage({ currentTab: $currentTab })
            .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
        } else if (this.currentTab === Constants.NAV_PLAN) {
          PlanPage()
            .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
        } else if (this.currentTab === Constants.NAV_SOCIAL) {
          SocialPage()
            .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
        } else if (this.currentTab === Constants.NAV_PROFILE) {
          ProfilePage()
            .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .layoutWeight(1)
    .backgroundColor('#F9FAFB')
  }
  .width('100%')
  .height('100%')

  // 启动页
  if (this.showSplash) {
    SplashPage({
      onFinish: () => {
        this.showSplash = false
      }
    })
  }
}
.width('100%')
.height('100%')
```

#### 状态栏颜色
```arkts
private getStatusBarColor(): ResourceColor {
  switch (this.currentTab) {
    case Constants.NAV_PLAN:
      return '#14B8A6'
    case Constants.NAV_PROFILE:
      return '#14B8A6'
    default:
      return '#F9FAFB'
  }
}
```

---

### 3. 启动页

#### SplashPage.ets
启动页，展示应用 Logo 和名称，2 秒后自动跳转到主页面。

#### 启动页结构
```arkts
Stack({ alignContent: Alignment.Center }) {
  Column() {
    // Logo
    Image($r('app.media.ic_splash_logo'))
      .width(80)
      .height(80)

    // 标题
    Text('鸿蒙运动健康')
      .fontSize(24)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1F2937')
      .margin({ top: 16 })

    // 副标题
    Text('HarmonyOS Health')
      .fontSize(14)
      .fontColor('#9CA3AF')
      .margin({ top: 4 })

    // 加载指示器
    LoadingProgress()
      .width(24)
      .height(24)
      .color('#14B8A6')
      .margin({ top: 32 })
  }
  .width('100%')
  .height('100%')
  .justifyContent(FlexAlign.Center)
  .backgroundColor(Color.White)
}
.width('100%')
.height('100%')
```

#### 启动页逻辑
```arkts
async aboutToAppear() {
  await sleep(2000)
  this.onFinish()
}
```

---

### 4. 备份恢复 Ability

#### TabletBackupAbility.ets
平板端备份恢复 Ability，支持应用数据的备份和恢复。

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的所有公共组件、工具类和数据仓库
- **home**: 依赖 Home 模块
- **plan**: 依赖 Plan 模块
- **social**: 依赖 Social 模块
- **profile**: 依赖 Profile 模块

### 使用的主要组件
- **SideNavBar**: 侧边导航栏

### 使用的主要页面
- **HomePage**: 首页
- **PlanPage**: 运动计划页面
- **SocialPage**: 社交论坛页面
- **ProfilePage**: 个人中心页面

### 使用的主要工具
- **BreakpointSystem**: 断点系统（响应式适配）
- **RdbManager**: 数据库管理器
- **SocialRepository**: 社交数据仓库
- **PlanRepository**: 计划数据仓库
- **NotificationUtil**: 通知工具

---

## 状态管理

### 组件状态
```arkts
@State showSplash: boolean = true
```

### 全局状态
```arkts
@StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.LG
@StorageProp('statusBarHeight') statusBarHeight: number = 0
@StorageLink('currentTab') currentTab: string = Constants.NAV_HOME
```

---

## 响应式适配

### 断点判断
平板端固定使用 `BreakpointType.LG` 断点，不响应断点变化。

### 适配特性
| 特性 | 说明 |
|------|------|
| 导航方式 | 侧边导航栏 |
| 布局方式 | 双列布局（左侧导航 + 右侧内容） |
| 对话框位置 | 居中弹出 |
| 状态栏 | 沉浸式状态栏 |
| 页面切换动画 | 淡入淡出动画（200ms） |

---

## 交互流程

### 1. 应用启动流程
```
应用启动 
→ TabletAbility.onCreate 
→ 初始化 AI 建议缓存 
→ 初始化数据库和数据 
→ 初始化通知渠道 
→ TabletAbility.onWindowStageCreate 
→ 注册断点监听 
→ 设置沉浸式状态栏 
→ 获取状态栏高度 
→ 请求通知权限 
→ 加载首页 
→ 显示启动页 
→ 2 秒后跳转到主页面
```

### 2. Tab 切换流程
```
用户点击侧边导航栏 
→ 更新 currentTab 状态 
→ 切换页面内容（淡入淡出动画） 
→ 更新状态栏颜色
```

---

## 权限管理

### 通知权限
```arkts
notificationManager.requestEnableNotification(this.context).then(() => {
  hilog.info(DOMAIN, TAG, 'Notification permission granted')
}).catch((err: BusinessError) => {
  hilog.warn(DOMAIN, TAG, 'Notification permission denied or already set. Code: %{public}d', err.code)
})
```

---

## 数据初始化

### 数据库初始化
```arkts
await RdbManager.getInstance().init(this.context)
await SocialRepository.initData()
await PlanRepository.initData()
await SocialRepository.getPosts()
```

### 数据预加载
- **社交数据**: 预加载帖子列表，缓存到内存中
- **计划数据**: 预加载默认计划（如果数据库为空）
- **用户数据**: 首次访问时创建默认用户

---

## 构建配置

### build-profile.json5
```json5
{
  "apiType": "stageMode",
  "buildOption": {},
  "targets": [
    {
      "name": "default"
    }
  ]
}
```

---

## hvigorfile.ts

```typescript
import { hapTasks } from '@ohos/hvigor-ohos-plugin';
import { hapTasks } from '@ohos/hvigor-ohos-plugin';
export { hapTasks } from '@ohos/hvigor-ohos-plugin';
```