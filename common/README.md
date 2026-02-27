# Common 模块说明文档

## 模块概述

Common 模块是项目的核心公共库，提供跨端共享的组件、工具类、数据模型和数据库访问层。该模块被所有 Feature 模块和 Product 模块依赖，实现了代码复用和统一管理。

## 目录结构

```
common/
├── src/main/ets/
│   ├── api/                    # API 接口层
│   │   └── WeatherApi.ets      # 天气 API 封装（彩云天气 + 高德地图）
│   ├── components/             # 公共组件库
│   │   ├── ActivityRings.ets   # 活动圆环组件
│   │   ├── AIAssistantCard.ets # AI 助手卡片
│   │   ├── AiChatDialog.ets    # AI 聊天对话框
│   │   ├── BottomNavBar.ets    # 底部导航栏（手机端）
│   │   ├── EditProfileDialog.ets  # 编辑个人资料对话框
│   │   ├── HealthCard.ets      # 健康卡片
│   │   ├── HotTopicDialog.ets  # 热门话题对话框
│   │   ├── PlanCard.ets        # 计划卡片
│   │   ├── PlanCreateDialog.ets    # 创建计划对话框
│   │   ├── PlanDetailDialog.ets    # 计划详情对话框
│   │   ├── PlanExecuteDialog.ets   # 打卡执行对话框
│   │   ├── PostCard.ets       # 帖子卡片
│   │   ├── PostDetailDialog.ets    # 帖子详情对话框
│   │   ├── PostPublishDialog.ets   # 发布帖子对话框
│   │   ├── ProfileDetailDialogs.ets # 个人中心详情对话框集合
│   │   ├── ReportDialog.ets   # 举报对话框
│   │   ├── SettingsDialog.ets # 设置对话框
│   │   ├── SideNavBar.ets     # 侧边导航栏（平板端）
│   │   ├── StaticDialogs.ets  # 静态对话框集合
│   │   ├── TabletDialogs.ets  # 平板专用对话框
│   │   ├── TrainingPage.ets   # 沉浸式训练页面
│   │   ├── WeatherCard.ets    # 天气卡片
│   │   ├── WeatherDetailDialog.ets  # 天气详情对话框
│   │   └── WeeklyReportDialog.ets   # 周报对话框
│   ├── constants/              # 常量定义
│   │   ├── CommonConstants.ets # 通用常量（断点、颜色、尺寸）
│   │   └── Constants.ets       # 应用常量（导航、API配置等）
│   ├── db/                     # 数据库访问层
│   │   ├── ChatRepository.ets  # 聊天记录仓库
│   │   ├── HealthRepository.ets # 健康数据仓库
│   │   ├── PlanRepository.ets  # 计划数据仓库
│   │   ├── RdbManager.ets      # 关系型数据库管理器
│   │   ├── SocialRepository.ets # 社交数据仓库
│   │   └── UserRepository.ets  # 用户数据仓库
│   ├── model/                  # 数据模型
│   │   ├── ChatData.ets        # 聊天数据模型
│   │   ├── DistributedModels.ets # 分布式数据模型
│   │   ├── HealthData.ets      # 健康数据模型
│   │   ├── PlanData.ets        # 计划数据模型
│   │   ├── SocialData.ets      # 社交数据模型
│   │   ├── UserData.ets        # 用户数据模型
│   │   ├── WeatherData.ets     # 天气数据模型
│   │   └── WeatherModel.ets    # 天气 API 响应模型
│   ├── utils/                  # 工具类
│   │   ├── BreakpointSystem.ets    # 断点系统（响应式适配）
│   │   ├── DeepSeekUtil.ets        # DeepSeek AI 工具
│   │   ├── DistributedFileUtil.ets # 分布式文件工具
│   │   ├── DistributedObjectUtil.ets # 分布式对象工具
│   │   ├── HealthScoreUtil.ets     # 健康评分工具
│   │   ├── HttpUtil.ets            # HTTP 请求工具
│   │   ├── LocationUtil.ets        # 定位工具
│   │   ├── NotificationUtil.ets    # 通知工具
│   │   ├── PermissionUtil.ets      # 权限工具
│   │   └── SkyUtil.ets             # 天气图标工具
├── Index.ets                 # 模块入口，导出所有公共接口
├── build-profile.json5       # 构建配置
├── BuildProfile.ets          # 构建配置脚本
├── consumer-rules.txt        # 混淆规则
├── hvigorfile.ts             # Hvigor 构建脚本
└── oh-package.json5          # 依赖配置
```

## 主要功能模块

### 1. API 接口层

#### WeatherApi.ets
天气数据接口封装，集成彩云天气和高德地图服务：
- **getRealtime**: 获取实时天气
- **getDaily**: 获取天气预报
- **getAddress**: 逆地理编码（经纬度转地址）

---

### 2. 公共组件库

#### 导航组件
- **BottomNavBar**: 手机端底部导航栏，支持 Tab 切换和选中状态指示
- **SideNavBar**: 平板端侧边导航栏，包含 Logo、菜单、AI 助手入口和用户信息

#### 卡片组件
- **WeatherCard**: 天气卡片，显示当前位置、温度、天气状况和运动建议
- **HealthCard**: 健康指数卡片，展示综合健康评分、各维度评分和健康预警
- **AIAssistantCard**: AI 助手卡片，显示 AI 生成的健康建议
- **PlanCard**: 计划卡片，显示计划进度、周期和操作按钮
- **PostCard**: 帖子卡片，展示社交动态内容

#### 对话框组件
- **AiChatDialog**: AI 聊天对话框，支持流式对话和计划生成
- **PlanExecuteDialog**: 打卡执行对话框，输入运动时长、卡路里和心情
- **PlanDetailDialog**: 计划详情对话框，显示计划信息和支持加入操作
- **PlanCreateDialog**: 创建计划对话框，自定义计划标题、描述和颜色
- **PostDetailDialog**: 帖子详情对话框，展示完整内容和评论区
- **PostPublishDialog**: 发布帖子对话框，支持文字和图片输入
- **HotTopicDialog**: 热门话题对话框，展示话题列表
- **ReportDialog**: 举报对话框，选择举报原因
- **ProfileDetailDialogs**: 个人中心详情对话框集合（我的数据、我的目标、运动记录等）
- **StaticDialogs**: 静态对话框集合（设备、通知、成就、隐私、帮助、关于）
- **TabletDialogs**: 平板专用对话框（主题、最近成就）
- **SettingsDialog**: 设置对话框
- **WeeklyReportDialog**: 周报对话框，展示每周运动统计和健康趋势
- **WeatherDetailDialog**: 天气详情对话框，显示详细气象信息
- **EditProfileDialog**: 编辑个人资料对话框

#### 功能组件
- **ActivityRings**: 活动圆环组件，展示运动、站立、步数三个维度
- **TrainingPage**: 沉浸式训练页面，支持计时、卡路里、动态指标追踪和长按结束

---

### 3. 常量定义

#### CommonConstants.ets
通用常量配置：
- **断点配置**: sm (0vp)、md (600vp)、lg (840vp)、xl (1320vp)
- **颜色常量**: 品牌色、功能色、健康指数颜色、天气颜色、背景色、文字颜色、边框颜色
- **尺寸常量**: 圆角、间距、字体大小、导航栏高度、图标大小

#### Constants.ets
应用级常量：
- **导航项**: home、plan、social、profile
- **颜色常量**: 主色调、渐变色
- **API 配置**: 彩云天气 Token、高德地图 Key
- **断点常量**: 栅格列数、间距、边距

---

### 4. 数据库访问层

#### RdbManager.ets
关系型数据库管理器：
- **单例模式**: 全局唯一数据库实例
- **表结构管理**: 创建 8 张分布式表（posts、comments、following、plans、plan_records、chat_history、health_metrics、user_profile）
- **分布式支持**: 设置分布式表，支持多端数据同步

#### HealthRepository.ets
健康数据仓库：
- **数据聚合**: 从 plan_records 聚合运动/心情数据
- **评分计算**: 调用 HealthScoreUtil 计算综合健康评分
- **快照持久化**: 保存每日健康快照到 health_metrics 表
- **趋势查询**: 获取近 N 天的健康趋势
- **分布式同步**: 监听远端数据变更，触发 UI 刷新
- **步数/心率管理**: 跨端统一的步数和心率读写

#### PlanRepository.ets
计划数据仓库：
- **计划管理**: 加入计划、删除计划、获取用户计划
- **打卡功能**: 记录运动时长、卡路里和心情
- **统计数据**: 获取今日目标、本周统计数据
- **图标映射**: 根据计划标题自动匹配图标
- **分布式同步**: 监听远端数据变更

#### SocialRepository.ets
社交数据仓库：
- **帖子管理**: 获取帖子、发布帖子、更新帖子
- **评论管理**: 获取评论、添加评论
- **关注管理**: 关注用户、取消关注、获取关注列表
- **收藏管理**: 获取收藏的帖子
- **Mock 数据**: 初始化默认帖子和关注用户
- **分布式同步**: 监听远端数据变更

#### UserRepository.ets
用户数据仓库：
- **用户信息**: 获取用户、保存用户信息
- **头像支持**: 支持 Emoji、网络图片、分布式文件
- **分布式同步**: 监听远端数据变更

#### ChatRepository.ets
聊天记录仓库：
- **消息管理**: 获取聊天记录、添加消息、清除历史
- **分布式同步**: 监听远端数据变更

---

### 5. 数据模型

#### HealthData.ets
健康数据模型：
- **HeartRateData**: 心率数据（bpm、状态、趋势）
- **SleepData**: 睡眠数据（时长、质量、深睡、浅睡、REM）
- **StepData**: 步数数据（当前步数、目标、距离、卡路里）
- **HealthData**: 综合健康数据，包含健康评分、各维度评分、健康预警、综合建议

#### PlanData.ets
计划数据模型：
- **PlanStatus**: 计划状态枚举（未开始、进行中、已完成、已暂停、已放弃）
- **PlanItem**: 计划项目（标题、时间、时长、图标、状态、卡路里）
- **PlanData**: 运动计划（标题、描述、周期、进度、下一训练、渐变色、难度、参与人数）
- **HistoryPlan**: 历史计划
- **TodayGoalData**: 今日目标数据（运动分钟、消耗卡路里、完成项目数、公里数、平均心率、完成率）
- **PlanRecord**: 计划打卡记录

#### UserData.ets
用户数据模型：
- **Achievement**: 成就勋章（图标、标题、描述、获得时间）
- **UserStats**: 用户统计数据（运动天数、总时长、总公里数、总卡路里、总勋章数、关注数、粉丝数、帖子数）
- **MembershipInfo**: 会员信息（VIP 等级、剩余天数、功能特权）
- **UserData**: 用户数据（ID、昵称、头像、签名、手机号、爱好、统计数据、会员信息、成就列表）
- **MenuItemModel**: 菜单项模型

#### SocialData.ets
社交数据模型：
- **Comment**: 评论（用户、内容、时间、点赞数）
- **FollowedUser**: 关注用户（ID、名称、头像、简介）
- **PostData**: 帖子数据（用户、内容、图片、话题、点赞、评论、分享、是否点赞、是否收藏、评论列表）
- **TrendingTopicModel**: 热门话题（标签、热度）
- **RecommendUserModel**: 推荐用户（头像、名称、粉丝数、是否关注）
- **HotSearchModel**: 热门搜索（关键词、是否热门）

#### WeatherData.ets
天气数据模型：
- **WeatherCondition**: 天气状况枚举（晴、多云、雨、雪、雾、风、暴风雨）
- **AirQualityEnum**: 空气质量等级（优、良、中、差、很差）
- **WeatherData**: 天气数据（位置、温度、状况、湿度、风速、紫外线、空气质量、运动建议、小时预报）

#### ChatData.ets
聊天数据模型：
- **MessageRole**: 消息角色枚举（用户、助手、系统）
- **MessageType**: 消息类型枚举（文本、计划卡片）
- **ChatMessage**: 聊天消息（ID、角色、内容、类型、时间戳、计划数据）

#### DistributedModels.ets
分布式数据模型：
- **DistributedPost**: 分布式帖子对象（用于多端同步）
- **DistributedFeed**: 分布式信息流对象（同步整个帖子列表）

#### WeatherModel.ets
天气 API 响应模型：
- **CaiyunBaseResponse**: 彩云天气基础响应
- **RealtimeResponse**: 实时天气响应
- **DailyResponse**: 天气预报响应
- **GaodeResponse**: 高德地图响应

---

### 6. 工具类

#### BreakpointSystem.ets
断点系统，用于响应式适配：
- **断点类型**: sm（小屏）、md（中屏）、lg（大屏）、xl（超大屏）
- **断点值**: 0vp、600vp、840vp、1320vp
- **监听注册**: 注册媒体查询监听，自动更新当前断点
- **设备判断**: isTablet()、isPhone()

#### DeepSeekUtil.ets
DeepSeek AI 工具：
- **chat**: 发送聊天请求（非流式）
- **chatStream**: 流式聊天请求，支持实时 token 返回
- **generateSuggestion**: 生成运动建议（结合天气和健康状况）
- **generatePlan**: 生成详细计划（返回 JSON 格式）
- **generateWeeklyReport**: 生成周报（基于运动统计和健康趋势）
- **extractJson**: 从 AI 返回中提取纯 JSON 字符串

#### HealthScoreUtil.ets
健康评分工具：
- **评分公式**: HealthScore = w1·S_exercise + w2·S_consistency + w3·S_mood + w4·S_environment + w5·S_vitals
- **评分维度**:
  - S_exercise: 运动充足度（时长 + 卡路里与目标的比值）
  - S_consistency: 运动连续性（近7天打卡天数占比）
  - S_mood: 主观感受（打卡心情均值）
  - S_environment: 环境适宜度（天气 + AQI）
  - S_vitals: 生命体征模拟（心率 + 睡眠 + 步数）
- **输出结果**: 综合评分（0-100）、等级（优秀/良好/一般/较差/需改善）、各维度评分、健康预警、综合建议
- **generateSimulatedVitals**: 生成基于当日数据的模拟生命体征（心率/步数随时间推移自然变化）

#### HttpUtil.ets
HTTP 请求工具：
- **getCaiyunClient**: 获取彩云天气 API 客户端
- **getGaodeClient**: 获取高德地图 API 客户端
- **拦截器**: 请求拦截、响应拦截、错误处理

#### LocationUtil.ets
定位工具：
- **getCurrentLocation**: 获取当前位置（经纬度）

#### PermissionUtil.ets
权限工具：
- **requestPermissions**: 申请权限
- **checkPermission**: 检查是否拥有权限

#### DistributedObjectUtil.ets
分布式对象工具：
- **createObject**: 创建分布式对象
- **onChange**: 监听对象变更
- **offChange**: 停止监听
- **joinSession**: 加入组网

#### DistributedFileUtil.ets
分布式文件工具：
- **copyToDistributedDir**: 将本地文件复制到分布式目录
- **getDistributedFilePath**: 获取分布式文件的完整路径
- **isDistributedFile**: 检查是否为分布式文件标记
- **resolveImagePath**: 解析图片路径（支持分布式文件）

#### NotificationUtil.ets
通知工具：
- **initNotificationSlots**: 初始化通知渠道（运动进行中、社交互动、日报/营销）
- **publishNotification**: 发布普通文本通知
- **publishLongTextNotification**: 发布长文本通知（用于 AI 日报）
- **publishMultiLineNotification**: 发布多行文本通知（用于社交列表）
- **publishDailyReminder**: 发布每日提醒（ReminderAgent）
- **cancelNotification**: 取消通知
- **cancelReminder**: 取消提醒

#### SkyUtil.ets
天气图标映射工具：
- **getIcon**: 获取天气图标
- **getBg**: 获取天气背景图
- **getDesc**: 获取天气中文描述

---

## 模块入口

Index.ets 导出所有公共接口，包括：
- 常量：commonConstants、colorConstants、sizeConstants、Constants、BreakpointConstants
- 断点系统：BreakpointSystem、BreakpointValue、BreakpointType、breakpointSystem
- 数据模型：HealthData、PlanData、UserData、PostData、WeatherData、ChatData 等
- 组件：BottomNavBar、SideNavBar、WeatherCard、HealthCard、AIAssistantCard、PlanCard、PostCard 等
- 工具类：PermissionUtil、LocationUtil、DistributedObjectUtil、DistributedFileUtil、SkyUtil、HttpUtil、DeepSeekUtil、HealthScoreUtil、NotificationUtil
- 数据库：RdbManager、SocialRepository、PlanRepository、ChatRepository、UserRepository、HealthRepository

---

## 依赖关系

- **@ohos/axios**: HTTP 请求库
- **@ohos/data.relationalStore**: 关系型数据库
- **@ohos.data.distributedDataObject**: 分布式数据对象
- **@ohos.geoLocationManager**: 定位服务
- **@ohos.abilityAccessCtrl**: 权限管理
- **@kit.NotificationKit**: 通知服务
- **@kit.BackgroundTasksKit**: 后台任务（ReminderAgent）
- **@kit.CoreFileKit**: 文件 I/O
- **@kit.AbilityKit**: Ability 上下文

---

## 分布式特性

Common 模块支持多端分布式协同：
1. **分布式数据库**: 8 张表设置为分布式表，支持跨端数据同步
2. **分布式对象**: 用于会话协同（Handoff），支持跨端继续阅读
3. **分布式文件**: 支持跨端文件共享（如头像、帖子图片）
4. **数据监听**: 各 Repository 监听远端数据变更，自动刷新 UI


