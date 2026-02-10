/**
 * 社交论坛页面
 * 完全还原React原型效果
 * 包含：搜索框（可吸附）、热门搜索、微博风格帖子列表
 */
import {
  Constants,
  BreakpointType,
  PostData,
  PostCard,
  ReportDialog,
  PostDetailDialog,
  PostPublishDialog,
  HotTopicDialog,
  DistributedObjectUtil,
  DistributedFileUtil,
  RdbManager,
  SocialRepository,
  FollowedUser
} from '@ohos/common'
import { promptAction } from '@kit.ArkUI'

import { common } from '@kit.AbilityKit'
import distributedDataObject from '@ohos.data.distributedDataObject'

@Component
export struct SocialPage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State searchText: string = ''
  @State posts: PostData[] = [] // Displayed posts
  private allPosts: PostData[] = [] // Source of truth
  @State reportingPostId: string = ''
  
  // 分布式对象 - 用于会话协同 (Handoff)
  private distributedSession: distributedDataObject.DataObject | null = null

  private allHotSearches: string[] = [
    '减脂食谱', '跑步技巧', '瑜伽入门', '增肌饮食', '睡眠改善',
    '马拉松训练', 'HIIT教程', '冥想放松', '健身房推荐', '运动装备',
    '核心力量', '体态矫正', '运动康复', '普拉提', '尊巴舞蹈',
    '游泳技巧', '骑行路线', '登山装备', '滑雪入门', '冲浪体验'
  ]
  @State hotSearches: string[] = []
  @StorageProp('isDBReady') @Watch('onDBReadyChange') isDBReady: boolean = false

  onDBReadyChange() {
    if (this.isDBReady) {
      this.reloadPosts();
      this.refreshRecommendStatus();
    }
  }

  @StorageLink('jumpToPostId') @Watch('onJumpToPostIdChange') jumpToPostId: string = ''

  onJumpToPostIdChange() {
    if (this.jumpToPostId) {
      this.handleJumpToPost(this.jumpToPostId);
    }
  }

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

    // 7. 初始化推荐关注状态 (Moved to DB Ready check)
    // this.refreshRecommendStatus();
  }

  async refreshRecommendStatus() {
    console.info('Refreshing recommend status...');
    
    // Use Promise.all for parallel checking to speed up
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
    
    // 整体替换以确保 UI 刷新
    this.recommendUsers = newUsers;
  }

  initDistributedSession() {
    const context = getContext(this) as common.UIAbilityContext;
    // 定义数据结构
    const source = new SessionDataClass();
    this.distributedSession = DistributedObjectUtil.getInstance().createObject(context, source);
    
    DistributedObjectUtil.getInstance().onChange(this.distributedSession, (sessionId, fields) => {
      if (fields.includes('currentPostId') && this.distributedSession) {
        const remotePostId = this.distributedSession['currentPostId'] as string;
        const remoteDevice = this.distributedSession['deviceName'] as string;
        const timestamp = this.distributedSession['timestamp'] as number;
        
        // 简单防抖：如果时间戳在 5 秒内，且不是本机发的（这里简化判断，实际应比对 deviceId）
        if (remotePostId && Date.now() - timestamp < 5000) {
           // 提示用户是否继续阅读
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

  handleJumpToPost(postId: string) {
    AppStorage.setOrCreate('jumpToPostId', ''); // 清除
    const targetPost = this.allPosts.find(p => p.id === postId);
    if (targetPost) {
      this.openDetail(targetPost);
    } else {
      // 可能还没加载到或者不存在
      promptAction.showToast({ message: '未找到该帖子' });
    }
  }
  
  updateDistributedSession(postId: string) {
    if (this.distributedSession) {
      this.distributedSession['currentPostId'] = postId;
      this.distributedSession['deviceName'] = this.currentBreakpoint === BreakpointType.LG ? 'Tablet' : 'Phone';
      this.distributedSession['timestamp'] = Date.now();
    }
  }

  async reloadPosts() {
    this.allPosts = await SocialRepository.getPosts();
    this.filterPosts();
  }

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

  reportDialogController: CustomDialogController = new CustomDialogController({
    builder: ReportDialog({
      onConfirm: (reason: string) => {
        promptAction.showToast({ message: '已举报: ' + reason })
      }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true
  })

  detailDialogController: CustomDialogController | null = null
  publishDialogController: CustomDialogController | null = null
  
  hotTopicDialogController: CustomDialogController = new CustomDialogController({
    builder: HotTopicDialog({
      onTopicClick: (topic: string) => {
        this.searchText = topic
        this.filterPosts()
      }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true
  })

  openDetail(post: PostData) {
    // 更新分布式会话状态，通知其他设备
    this.updateDistributedSession(post.id);

    this.detailDialogController = new CustomDialogController({
      builder: PostDetailDialog({
        post: post
      }),
      alignment: DialogAlignment.Center,
      customStyle: true
    })
    this.detailDialogController.open()
  }

  openPublish() {
    this.publishDialogController = new CustomDialogController({
      builder: PostPublishDialog({
        onPublish: (content: string, images: string[], topics: string[]) => {
          this.handlePublish(content, images, topics)
        }
      }),
      alignment: DialogAlignment.Center,
      customStyle: true
    })
    this.publishDialogController.open()
  }

  async handlePublish(content: string, images: string[], topics: string[]) {
    // 处理图片：复制到分布式目录
    const distributedImages: string[] = []
    for (const imgUri of images) {
      const fileName = await DistributedFileUtil.copyToDistributedDir(imgUri)
      if (fileName) {
        // 只存储文件名，不存储完整路径，以便跨设备解析
        distributedImages.push(fileName)
      } else {
        // 降级处理：如果复制失败，仍使用本地路径（可能无法在对端显示）
        distributedImages.push(imgUri)
      }
    }

    // 模拟当前用户
    const newPost = PostData.create(
      Date.now().toString(),
      '👨‍💻',
      '我',
      false,
      '刚刚',
      content,
      distributedImages,
      0,
      0,
      0,
      false,
      topics
    )

    // 写入 DB
    await SocialRepository.addPost(newPost)

    // 重新加载并刷新
    await this.reloadPosts()
    
    promptAction.showToast({ message: '发布成功' })
  }

  swapHotSearches() {
    const shuffled = [...this.allHotSearches].sort(() => 0.5 - Math.random())
    this.hotSearches = shuffled.slice(0, 10)
  }

  private trendingTopics: LocalTrendingTopic[] = [
    new LocalTrendingTopic('#跑步打卡', '5.2万讨论'),
    new LocalTrendingTopic('#健身干货', '3.8万讨论'),
    new LocalTrendingTopic('#减脂餐', '2.9万讨论'),
    new LocalTrendingTopic('#瑜伽日常', '1.5万讨论')
  ]

  // 静态配置数据 (Source of Truth for List Structure)
  private readonly DEFAULT_RECOMMEND_USERS: LocalRecommendUser[] = [
    new LocalRecommendUser('u1', '🏃‍♂️', '晨跑小队长', '12.5万', '每天五公里，健康你我他'),
    new LocalRecommendUser('u2', '🧘‍♀️', '瑜伽安娜', '8.3万', '身心合一，专注当下'),
    new LocalRecommendUser('u3', '💪', '力量训练营', '6.1万', '增肌减脂，科学训练'),
    new LocalRecommendUser('u4', '🥗', '健康饮食指南', '5.5万', '吃出健康，吃出好身材')
  ];

  @State recommendUsers: LocalRecommendUser[] = [
    new LocalRecommendUser('u1', '🏃‍♂️', '晨跑小队长', '12.5万', '每天五公里，健康你我他'),
    new LocalRecommendUser('u2', '🧘‍♀️', '瑜伽安娜', '8.3万', '身心合一，专注当下'),
    new LocalRecommendUser('u3', '💪', '力量训练营', '6.1万', '增肌减脂，科学训练'),
    new LocalRecommendUser('u4', '🥗', '健康饮食指南', '5.5万', '吃出健康，吃出好身材')
  ]; // Initial data to avoid empty list flickering

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // 平板端标题
        if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            Column() {
              Text('社交论坛')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1F2937')

              Text('发现精彩运动内容，结识运动伙伴')
                .fontSize(14)
                .fontColor('#6B7280')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Button() {
              Row() {
                Text('✏️')
                  .fontSize(16)
                Text('发布动态')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Color.White)
                  .margin({ left: 8 })
              }
            }
            .height(40)
            .backgroundColor('#14B8A6')
            .borderRadius(Constants.RADIUS_FULL)
            .padding({ left: 20, right: 20 })
            .onClick(() => {
              this.openPublish()
            })
          }
          .width('100%')
          .padding({ left: 24, right: 24, top: 24, bottom: 16 })
        }

        // 主内容区
        if (this.currentBreakpoint === BreakpointType.LG) {
          Row() {
            // 左侧主内容
            Column() {
              this.MainContent()
            }
            .layoutWeight(2)

            // 右侧边栏
            Column() {
              this.SidebarContent()
            }
            .layoutWeight(1)
            .margin({ left: 20 })
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 24, right: 24 })
          .alignItems(VerticalAlign.Top)
        } else {
          this.MainContent()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F9FAFB')

      // 发帖按钮 - 手机端
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Column() {
          Button() {
            Text('✏️')
              .fontSize(24)
          }
          .width(56)
          .height(56)
          .borderRadius(28)
          .backgroundColor('#14B8A6')
          .shadow({
            radius: 12,
            color: 'rgba(20, 184, 166, 0.4)',
            offsetY: 4
          })
          .onClick(() => {
            this.openPublish()
          })
        }
        .margin({ right: 16, bottom: 80 })
        .zIndex(999) // Ensure it's on top
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  MainContent() {
    Scroll() {
      Column() {
        // 搜索框
        Row() {
          Text('🔍')
            .fontSize(18)
            .margin({ left: 12 })

          TextInput({ placeholder: '搜索运动话题、用户、内容...', text: this.searchText })
            .fontSize(14)
            .backgroundColor(Color.Transparent)
            .layoutWeight(1)
            .height('100%')
            .onChange((value: string) => {
              this.searchText = value
              this.filterPosts()
            })
        }
        .width('100%')
        .height(48)
        .backgroundColor('#F3F4F6')
        .borderRadius(Constants.RADIUS_FULL)
        .margin(this.currentBreakpoint === BreakpointType.LG ? 0 : { left: 16, right: 16 })

        // 热门搜索
        Column() {
          Row() {
            Text('热门搜索')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')

            Blank()

            Text('换一换')
              .fontSize(12)
              .fontColor('#9CA3AF')
              .onClick(() => {
                this.swapHotSearches()
              })
          }
          .width('100%')
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.hotSearches, (tag: string, index: number) => {
              Text((index < 3 ? '🔥 ' : '') + tag)
              .fontSize(12)
              .fontColor(index < 3 ? '#EA580C' : '#4B5563')
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor(index < 3 ? '#FFF7ED' : '#F3F4F6')
              .borderRadius(Constants.RADIUS_FULL)
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                this.searchText = tag
                this.filterPosts()
              })
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(this.currentBreakpoint === BreakpointType.LG ? 20 : 16)
        .margin({ top: 12 })
        .backgroundColor(Color.White)
        .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)

        // 帖子列表
        Column() {
          if (this.posts.length === 0) {
            // 空状态
            Column() {
              Text('暂无相关内容')
                .fontSize(14)
                .fontColor('#9CA3AF')
                .margin({ top: 40 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          } else {
            ForEach(this.posts, (post: PostData) => {
              PostCard({
                post: post,
                currentBreakpoint: this.currentBreakpoint,
                onMoreClick: () => {
                  this.showMoreMenu(post)
                },
                onContentClick: () => {
                  this.openDetail(post)
                },
                onCommentClick: () => {
                  this.openDetail(post)
                }
              })
                .margin({ top: this.currentBreakpoint === BreakpointType.LG ? 12 : 0 })
                .border(this.currentBreakpoint === BreakpointType.LG ? {} : {
                  width: { bottom: 1 },
                  color: '#F3F4F6'
                })
            })
          }
        }
        .margin({ top: 12 })
        .alignItems(HorizontalAlign.Start) // 确保顶部对齐

        // 加载更多 (已移除)
        // Row() { ... }
      }
      .width('100%')
      .padding(this.currentBreakpoint === BreakpointType.LG ? { top: 0 } : { top: 12 })
      .alignItems(HorizontalAlign.Start) // 确保搜索框在顶部
    }
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.Top) // 确保 Scroll 内容从顶部开始
  }

  @Builder
  MoreMenu(post: PostData) {
    Menu() {
      MenuItem({ content: '举报' })
        .onClick(() => {
          this.reportingPostId = post.id
          this.reportDialogController.open()
        })
    }
  }

  showMoreMenu(post: PostData) {
    // 实际开发中，bindMenu 绑定在组件上更方便。
    // 这里由于 PostCard 是子组件，通过回调触发，需要一种方式显示菜单。
    // 简化处理：直接显示举报弹窗，或者使用 actionSheet
    // 根据需求 "先显示二级菜单，再选择举报"，使用 ActionSheet 比较合适
    ActionSheet.show({
      title: '更多操作',
      message: '请选择',
      autoCancel: true,
      alignment: DialogAlignment.Bottom,
      offset: { dx: 0, dy: -10 },
      sheets: [
        {
          title: '举报',
          action: () => {
            this.reportingPostId = post.id
            this.reportDialogController.open()
          }
        }
      ]
    })
  }

  @Builder
  SidebarContent() {
    Scroll() {
      Column() {
        // 热门话题
        Column() {
          Text('🔥 热门话题')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .margin({ bottom: 16 })

          ForEach(this.trendingTopics, (topic: LocalTrendingTopic) => {
            Row() {
              Text(topic.tagText)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#14B8A6')

              Blank()

              Text(topic.countText)
                .fontSize(12)
                .fontColor('#9CA3AF')
            }
            .width('100%')
            .padding({ top: 12, bottom: 12 })
            .border({
              width: { bottom: 1 },
              color: '#F9FAFB'
            })
            .onClick(() => {
              this.searchText = topic.tagText
              this.filterPosts()
            })
          })

          Text('查看更多话题')
            .fontSize(13)
            .fontColor('#14B8A6')
            .margin({ top: 12 })
            .width('100%')
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.hotTopicDialogController.open()
            })
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(Constants.RADIUS_LG)
        .shadow({
          radius: 4,
          color: 'rgba(0, 0, 0, 0.03)',
          offsetY: 2
        })

        // 推荐关注
        Column() {
          Text('💡 推荐关注')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .margin({ bottom: 16 })

          ForEach(this.recommendUsers, (user: LocalRecommendUser) => {
            Row() {
              Stack({ alignContent: Alignment.Center }) {
                Text(user.avatarIcon)
                  .fontSize(24)
              }
              .width(48)
              .height(48)
              .borderRadius(24)
              .backgroundColor('#F3F4F6')

              Column() {
                Text(user.userName)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#1F2937')

                Text(`${user.followersCount} 粉丝`)
                  .fontSize(12)
                  .fontColor('#9CA3AF')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 12 })

              Text(user.isFollowing ? '已关注' : '关注')
                .fontSize(13)
                .fontColor(user.isFollowing ? '#9CA3AF' : '#14B8A6')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .border({
                  width: 1,
                  color: user.isFollowing ? '#D1D5DB' : '#14B8A6'
                })
                .borderRadius(Constants.RADIUS_FULL)
                .onClick(async () => {
                  const index = this.recommendUsers.indexOf(user)
                  if (index !== -1) {
                    const newState = !user.isFollowing
                    
                    // 数据库操作
                    if (newState) {
                      await SocialRepository.followUser(new FollowedUser(user.id, user.userName, user.avatarIcon, user.bio));
                      promptAction.showToast({ message: '已关注' })
                    } else {
                      await SocialRepository.unfollowUser(user.id);
                      promptAction.showToast({ message: '已取消关注' })
                    }

                    // 更新本地状态 - 触发更新
                    this.refreshRecommendStatus();
                  }
                })
            }
            .width('100%')
            .margin({ bottom: 16 })
          }, (user: LocalRecommendUser) => user.id + '_' + user.isFollowing)
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(Constants.RADIUS_LG)
        .shadow({
          radius: 4,
          color: 'rgba(0, 0, 0, 0.03)',
          offsetY: 2
        })
        .margin({ top: 16 })

        // 活动推广
          Column() {
            Text('🏆')
              .fontSize(32)

            Text('线上马拉松挑战')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 12 })

            Text('完成21km获得专属勋章和奖励')
              .fontSize(13)
              .fontColor('rgba(255, 255, 255, 0.8)')
              .margin({ top: 4 })

            Button('立即参加')
              .width('100%')
              .height(40)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#8B5CF6')
              .backgroundColor(Color.White)
              .borderRadius(Constants.RADIUS_MD)
              .margin({ top: 16 })
          }
          .width('100%')
          .padding(20)
          .alignItems(HorizontalAlign.Start)
          .borderRadius(Constants.RADIUS_LG)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [['#8B5CF6', 0], ['#A855F7', 1]]
          })
          .margin({ top: 16 })

          // Tablet端发帖按钮
          Button('发布动态')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .backgroundColor('#14B8A6')
            .borderRadius(Constants.RADIUS_LG)
            .margin({ top: 16 })
            .onClick(() => {
              this.openPublish()
            })
        }
        .width('100%')
    }
    .width('100%')
    .scrollBar(BarState.Off)
  }
}

// 本地接口定义 - 页面级使用
class LocalTrendingTopic {
  tagText: string = ''
  countText: string = ''

  constructor(tagText: string, countText: string) {
    this.tagText = tagText
    this.countText = countText
  }
}

@Observed
class LocalRecommendUser {
  id: string = ''
  avatarIcon: string = ''
  userName: string = ''
  followersCount: string = ''
  bio: string = ''
  isFollowing: boolean = false

  constructor(id: string, avatarIcon: string, userName: string, followersCount: string, bio: string, isFollowing: boolean = false) {
    this.id = id
    this.avatarIcon = avatarIcon
    this.userName = userName
    this.followersCount = followersCount
    this.bio = bio
    this.isFollowing = isFollowing
  }
}

class SessionDataClass {
  currentPostId: string | undefined = undefined;
  deviceName: string | undefined = undefined;
  timestamp: number | undefined = undefined;
}
