# Social 模块说明文档

## 模块概述

Social 模块是社交论坛模块，提供帖子浏览、发布、评论、点赞、收藏、关注等功能。支持搜索、热门话题、推荐用户等社交特性，并实现跨端会话协同（Handoff）。

## 目录结构

```
features/social/
├── src/main/ets/
│   └── pages/
│       └── SocialPage.ets   # 社交页面主组件
├── Index.ets                # 模块入口
├── build-profile.json5      # 构建配置
├── BuildProfile.ets         # 构建配置脚本
├── .gitignore
├── hvigorfile.ts            # Hvigor 构建脚本
└── oh-package.json5         # 依赖配置
```

## 主要功能

### 1. 数据初始化

#### 初始化流程
```arkts
async aboutToAppear() {
  // 0. 初始化工具类
  DistributedFileUtil.init(getContext(this) as common.UIAbilityContext)

  this.swapHotSearches()
  
  // 1. 初始化 DB
  await RdbManager.getInstance().init(getContext(this) as common.UIAbilityContext);
  
  // 2. 初始化预置数据
  await SocialRepository.initData();
  
  // 3. 加载数据
  await this.reloadPosts();
  
  // 4. 监听分布式数据变更 (DB)
  SocialRepository.onDataChange(() => {
    this.reloadPosts();
    this.refreshRecommendStatus();
  });

  // 5. 初始化分布式会话对象 (Object)
  this.initDistributedSession();

  // 6. 检查是否需要跳转到详情 (初始化时也检查一次)
  if (this.jumpToPostId) {
    this.handleJumpToPost(this.jumpToPostId);
  }

  // 7. 初始化推荐关注状态
  // this.refreshRecommendStatus();
}
```

#### 数据预置
- **默认关注用户**: 晨跑小队长、瑜伽安娜、力量训练营、健康饮食指南
- **Mock 帖子**: 5 条示例帖子，包含健身、跑步、营养、瑜伽、程序员健身等主题
- **Mock 评论**: 每条帖子 2-5 条随机评论

---

### 2. 搜索功能

#### 搜索框
```arkts
Row() {
  Row() {
    Text('🔍').fontSize(16).margin({ left: 4 })
    TextInput({ placeholder: '搜索帖子、话题、用户' })
      .fontSize(14)
      .backgroundColor(Color.Transparent)
      .layoutWeight(1)
      .onChange((value: string) => {
        this.searchText = value
        this.filterPosts()
      })
  }
  .width('100%').padding({ left: 12, right: 12, top: 8, bottom: 8 })
  .backgroundColor('#F3F4F6').borderRadius(Constants.RADIUS_FULL)
}
.width('100%').padding({ left: 16, right: 16 })
```

#### 搜索过滤
```arkts
filterPosts() {
  if (!this.searchText) {
    this.posts = [...this.allPosts]
  } else {
    const keyword = this.searchText.toLowerCase()
    this.posts = this.allPosts.filter(post => 
      post.content.toLowerCase().includes(keyword) || 
      post.name.toLowerCase().includes(keyword) ||
      (post.topics && post.topics.some(t => t.toLowerCase().includes(keyword)))
    )
  }
}
```

#### 搜索范围
- 帖子内容
- 用户昵称
- 话题标签

---

### 3. 热门搜索

#### 热门搜索列表
```arkts
private allHotSearches: string[] = [
  '减脂食谱', '跑步技巧', '瑜伽入门', '增肌饮食', '睡眠改善',
  '马拉松训练', 'HIIT教程', '冥想放松', '健身房推荐', '运动装备',
  '核心力量', '体态矫正', '运动康复', '普拉提', '尊巴舞蹈',
  '游泳技巧', '骑行路线', '登山装备', '滑雪入门', '冲浪体验'
]
@State hotSearches: string[] = []
```

#### 热门搜索轮播
```arkts
swapHotSearches() {
  const first = this.allHotSearches.shift() ?? ''
  this.allHotSearches.push(first)
  this.hotSearches = this.allHotSearches.slice(0, 6)
}
```

#### 热门搜索交互
```arkts
Text(keyword)
  .fontSize(12)
  .fontColor('#6B7280')
  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
  .backgroundColor('#F3F4F6')
  .borderRadius(Constants.RADIUS_FULL)
  .onClick(() => {
    this.searchText = keyword
    this.filterPosts()
  })
```

---

### 4. 帖子列表

#### 帖子卡片
```arkts
PostCard({
  post: post,
  currentBreakpoint: this.currentBreakpoint,
  onLike: async () => {
    post.toggleLike()
    await SocialRepository.updatePost(post)
  },
  onBookmark: async () => {
    post.toggleBookmark()
    await SocialRepository.updatePost(post)
  },
  onDetail: () => {
    this.openDetail(post)
  }
})
```

#### 帖子数据流
1. 从 `SocialRepository.getPosts()` 加载所有帖子
2. 根据搜索关键词过滤帖子
3. 渲染帖子列表
4. 支持点赞、收藏、查看详情

---

### 5. 帖子详情

#### 详情对话框
```arkts
openDetail(post: PostData) {
  this.updateDistributedSession(post.id) // 更新分布式会话
  
  this.detailDialogController = new CustomDialogController({
    builder: PostDetailDialog({
      post: post,
      currentBreakpoint: this.currentBreakpoint,
      onLike: async () => {
        post.toggleLike()
        await SocialRepository.updatePost(post)
      },
      onBookmark: async () => {
        post.toggleBookmark()
        await SocialRepository.updatePost(post)
      },
      onComment: async (content: string) => {
        post.addComment(content, this.userData.nickname, this.userData.avatar)
        await SocialRepository.addComment(post.id, post.commentList[0])
      },
      onReport: () => {
        this.reportingPostId = post.id
        this.reportDialogController.open()
      }
    }),
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    customStyle: true
  })
  this.detailDialogController.open()
}
```

#### 详情功能
- **查看完整内容**: 显示帖子完整文字和图片
- **点赞/取消点赞**: 更新点赞数和状态
- **收藏/取消收藏**: 更新收藏状态
- **评论**: 输入评论内容，实时添加到评论列表
- **举报**: 选择举报原因

---

### 6. 发布帖子

#### 发布对话框
```arkts
openPublishDialog() {
  this.publishDialogController = new CustomDialogController({
    builder: PostPublishDialog({
      currentBreakpoint: this.currentBreakpoint,
      onPublish: async (content: string, images: string[]) => {
        const post = new PostData()
        post.id = `${Date.now()}_${Math.floor(Math.random() * 1000)}`
        post.name = this.userData.nickname
        post.avatar = this.userData.avatar
        post.content = content
        post.images = images
        post.time = '刚刚'
        post.likes = 0
        post.comments = 0
        post.shares = 0
        post.isLiked = false
        post.isBookmarked = false
        
        await SocialRepository.addPost(post)
        await this.reloadPosts()
        promptAction.showToast({ message: '发布成功！' })
      }
    }),
    alignment: this.currentBreakpoint === BreakpointType.LG ? DialogAlignment.Center : DialogAlignment.Bottom,
    customStyle: true
  })
  this.publishDialogController.open()
}
```

#### 发布流程
1. 用户输入帖子内容
2. 选择图片（可选，支持相册选择）
3. 点击"发布"
4. 将图片复制到分布式目录（支持跨端共享）
5. 写入 `posts` 表
6. 刷新帖子列表
7. 显示成功提示

---

### 7. 推荐用户

#### 推荐用户列表
```arkts
private DEFAULT_RECOMMEND_USERS: RecommendUserModel[] = [
  new RecommendUserModel('🏋️‍♂️', '健身教练老李', '2.3万粉丝', true),
  new RecommendUserModel('👩', '跑步爱好者小美', '1.8万粉丝', false),
  new RecommendUserModel('🧔', '营养师王博士', '5.6万粉丝', true),
  new RecommendUserModel('👱‍♀️', '瑜伽导师Anna', '3.2万粉丝', false),
  new RecommendUserModel('🧑‍💻', '程序员健身日记', '1.5万粉丝', false)
]
@State recommendUsers: LocalRecommendUser[] = []
```

#### 推荐用户卡片
```arkts
Row() {
  Stack({ alignContent: Alignment.Center }) {
    Text(user.avatarIcon).fontSize(24)
  }.width(48).height(48).borderRadius(24).backgroundColor('#F3F4F6')

  Column() {
    Text(user.userName).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1F2937')
    Text(user.followersCount).fontSize(12).fontColor('#9CA3AF').margin({ top: 2 })
  }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

  Button(user.isFollowing ? '已关注' : '关注')
    .fontSize(12)
    .fontColor(user.isFollowing ? '#9CA3AF' : '#14B8A6')
    .backgroundColor(user.isFollowing ? '#F3F4F6' : '#ECFDF5')
    .borderRadius(Constants.RADIUS_FULL)
    .onClick(() => {
      if (user.isFollowing) {
        this.unfollowUser(user.id)
      } else {
        this.followUser(user)
      }
    })
}
.width('100%').padding(12).backgroundColor(Color.White)
.borderRadius(Constants.RADIUS_LG).margin({ bottom: 8 })
```

#### 关注/取消关注
```arkts
async followUser(userId: string) {
  const user = this.DEFAULT_RECOMMEND_USERS.find(u => u.id === userId)
  if (user) {
    await SocialRepository.followUser({
      id: user.id,
      name: user.userName,
      avatar: user.avatarIcon,
      bio: ''
    })
    await this.refreshRecommendStatus()
  }
}

async unfollowUser(userId: string) {
  await SocialRepository.unfollowUser(userId)
  await this.refreshRecommendStatus()
}
```

---

### 8. 热门话题

#### 热门话题列表
```arkts
Column() {
  Row() {
    Text('🔥').fontSize(16).margin({ right: 4 })
    Text('热门话题').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1F2937')
    Blank()
  }.width('100%').margin({ bottom: 16 })

  ForEach(this.trendingTopics, (topic: TrendingTopicModel) => {
    Row() {
      Text(topic.tagText).fontSize(12).fontColor('#6B7280')
      Blank()
      Text(topic.countText).fontSize(12).fontColor('#9CA3AF')
    }.width('100%')
  })
}
.width('100%').padding(16).backgroundColor(Color.White)
.borderRadius(Constants.RADIUS_LG)
```

#### 热门话题数据
```arkts
private trendingTopics: TrendingTopicModel[] = [
  new TrendingTopicModel('#晨跑打卡', '234.5万'),
  new TrendingTopicModel('#健身日记', '189.3万'),
  new TrendingTopicModel('#减脂食谱', '156.7万'),
  new TrendingTopicModel('#瑜伽入门', '134.2万'),
  new TrendingTopicModel('#马拉松训练', '98.6万')
]
```

---

### 9. 跨端会话协同

#### 分布式会话初始化
```arkts
initDistributedSession() {
  const context = getContext(this) as common.UIAbilityContext;
  const source = new SessionDataClass();
  this.distributedSession = DistributedObjectUtil.getInstance().createObject(context, source);
  
  DistributedObjectUtil.getInstance().onChange(this.distributedSession, (sessionId, fields) => {
    if (fields.includes('currentPostId') && this.distributedSession) {
      const remotePostId = this.distributedSession['currentPostId'] as string;
      const remoteDevice = this.distributedSession['deviceName'] as string;
      const timestamp = this.distributedSession['timestamp'] as number;
      
      // 简单防抖：如果时间戳在 5 秒内，且不是本机发的
      if (remotePostId && Date.now() - timestamp < 5000) {
        promptAction.showDialog({
          title: '跨端协同',
          message: `检测到您在 ${remoteDevice || '其他设备'} 上正在浏览帖子，是否继续阅读？`,
          buttons: [
            { text: '取消', color: '#6B7280' },
            { text: '继续阅读', color: '#14B8A6' }
          ]
        }).then((resp) => {
          if (resp.index === 1) {
            this.handleJumpToPost(remotePostId);
          }
        });
      }
    }
  });
}
```

#### 更新会话状态
```arkts
updateDistributedSession(postId: string) {
  if (this.distributedSession) {
    this.distributedSession['currentPostId'] = postId;
    this.distributedSession['deviceName'] = this.currentBreakpoint === BreakpointType.LG ? 'Tablet' : 'Phone';
    this.distributedSession['timestamp'] = Date.now();
  }
}
```

#### 跨端协同流程
1. 用户在设备 A 上打开帖子详情
2. 更新分布式会话对象（包含帖子 ID、设备名称、时间戳）
3. 用户切换到设备 B
4. 设备 B 检测到分布式会话变更
5. 弹出提示："检测到您在其他设备上正在浏览帖子，是否继续阅读？"
6. 用户点击"继续阅读"，跳转到对应帖子详情

---

## 依赖关系

### 模块依赖
- **@ohos/common**: 依赖 Common 模块的所有公共组件、工具类和数据仓库

### 使用的主要组件
- **PostCard**: 帖子卡片
- **PostDetailDialog**: 帖子详情对话框
- **PostPublishDialog**: 发布帖子对话框
- **HotTopicDialog**: 热门话题对话框
- **ReportDialog**: 举报对话框

### 使用的主要仓库
- **SocialRepository**: 社交数据仓库

### 使用的主要工具
- **DistributedObjectUtil**: 分布式对象工具（会话协同）
- **DistributedFileUtil**: 分布式文件工具（图片跨端共享）
- **RdbManager**: 数据库管理器

### 使用的主要模型
- **PostData**: 帖子数据模型
- **Comment**: 评论数据模型
- **FollowedUser**: 关注用户数据模型
- **TrendingTopicModel**: 热门话题模型
- **RecommendUserModel**: 推荐用户模型

---

## 状态管理

### 组件状态
```arkts
@State searchText: string = ''
@State posts: PostData[] = [] // Displayed posts
private allPosts: PostData[] = [] // Source of truth
@State reportingPostId: string = ''
@State hotSearches: string[] = []
@State recommendUsers: LocalRecommendUser[] = []
```

### 全局状态
```arkts
@StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
@StorageProp('isDBReady') isDBReady: boolean = false
@StorageLink('jumpToPostId') jumpToPostId: string = ''
```

---

## 响应式适配

### 断点判断
```arkts
if (this.currentBreakpoint === BreakpointType.LG) {
  // 平板端布局
  this.TabletLayout()
} else {
  // 手机端布局
  this.PhoneLayout()
}
```

### 适配差异
| 特性 | 手机端 | 平板端 |
|------|--------|--------|
| 布局方式 | 单列纵向滚动 | 双列（左侧帖子列表 + 右侧推荐） |
| 热门搜索 | 显示 6 个关键词 | 显示 10 个关键词 |
| 推荐用户 | 显示 5 个用户 | 显示 5 个用户 |
| 热门话题 | 显示 5 个话题 | 显示 5 个话题 |
| 对话框位置 | 底部弹出 | 居中弹出 |

---

## 数据监听

```arkts
async aboutToAppear() {
  await RdbManager.getInstance().init(getContext(this) as common.UIAbilityContext);
  await SocialRepository.initData();
  await this.reloadPosts();
  
  // 监听分布式数据变更 (DB)
  SocialRepository.onDataChange(() => {
    this.reloadPosts();
    this.refreshRecommendStatus();
  });

  // 初始化分布式会话对象 (Object)
  this.initDistributedSession();

  // 检查是否需要跳转到详情
  if (this.jumpToPostId) {
    this.handleJumpToPost(this.jumpToPostId);
  }

  // 初始化推荐关注状态
  this.refreshRecommendStatus();
}

async refreshRecommendStatus() {
  const promises = this.DEFAULT_RECOMMEND_USERS.map(async (user) => {
    let isFollowing = false;
    try {
      isFollowing = await SocialRepository.isFollowing(user.id);
    } catch (e) {
      console.error(`Failed to check following status for ${user.id}: ${e}`);
    }
    return new LocalRecommendUser(
      user.id,
      user.avatarIcon,
      user.userName,
      user.followersCount,
      user.bio,
      isFollowing
    );
  });

  const newUsers = await Promise.all(promises);
  this.recommendUsers = newUsers;
}
```

---

## 交互流程

### 1. 发布帖子流程
```
用户点击"发布"按钮 
→ 打开发布对话框 
→ 输入帖子内容 
→ 选择图片（可选） 
→ 点击"发布" 
→ 将图片复制到分布式目录 
→ 写入 posts 表 
→ 刷新帖子列表 
→ 显示成功提示
```

### 2. 点赞流程
```
用户点击点赞按钮 
→ 切换点赞状态 
→ 更新点赞数 
→ 写入 posts 表 
→ 刷新 UI
```

### 3. 评论流程
```
用户点击评论按钮 
→ 输入评论内容 
→ 点击"发送" 
→ 添加到评论列表 
→ 更新评论数 
→ 写入 comments 表 
→ 更新 posts 表 
→ 刷新 UI
```

### 4. 关注流程
```
用户点击"关注"按钮 
→ 写入 following 表 
→ 刷新关注状态 
→ 更新按钮文本和样式
```

### 5. 跨端协同流程
```
用户在设备 A 上打开帖子详情 
→ 更新分布式会话对象（帖子 ID、设备名称、时间戳） 
→ 用户切换到设备 B 
→ 设备 B 检测到分布式会话变更 
→ 弹出提示："检测到您在其他设备上正在浏览帖子，是否继续阅读？" 
→ 用户点击"继续阅读" 
→ 跳转到对应帖子详情
```
