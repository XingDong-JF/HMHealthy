/**
 * 社交论坛页面
 * 完全还原React原型效果
 * 包含：搜索框（可吸附）、热门搜索、微博风格帖子列表
 */
import {
  Constants,
  BreakpointType,
  PostData,
  PostCard
} from '@ohos/common'

@Component
export struct SocialPage {
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State searchText: string = ''
  @State posts: PostData[] = this.initPosts()

  private hotSearches: string[] = [
    '减脂食谱', '跑步技巧', '瑜伽入门', '增肌饮食', '睡眠改善',
    '马拉松训练', 'HIIT教程', '冥想放松', '健身房推荐', '运动装备'
  ]

  private trendingTopics: LocalTrendingTopic[] = [
    new LocalTrendingTopic('#跑步打卡', '5.2万讨论'),
    new LocalTrendingTopic('#健身干货', '3.8万讨论'),
    new LocalTrendingTopic('#减脂餐', '2.9万讨论'),
    new LocalTrendingTopic('#瑜伽日常', '1.5万讨论')
  ]

  private recommendUsers: LocalRecommendUser[] = [
    new LocalRecommendUser('🏋️', '力量训练师', '12.5万'),
    new LocalRecommendUser('🏃‍♀️', '马拉松达人', '8.3万'),
    new LocalRecommendUser('🥗', '健康饮食家', '6.1万')
  ]

  private initPosts(): PostData[] {
    return [
      PostData.create('1', '👨‍🦱', '健身教练老李', true, '5分钟前',
        '分享一个很多人都做错的深蹲动作要点：\n\n1. 脚尖微微外展30度\n2. 膝盖跟随脚尖方向\n3. 下蹲时臀部先往后坐\n4. 保持核心收紧\n\n记住这四点，深蹲效果翻倍！💪',
        ['🏋️‍♂️'], 2341, 186, 423, false),
      PostData.create('2', '👩', '跑步爱好者小美', false, '15分钟前',
        '今天完成了人生第一个半程马拉松！21.0975公里，用时2小时05分钟。\n\n感谢这半年来的坚持，从5公里都跑不下来，到现在能完成半马。运动真的能改变一个人！#半马打卡 #跑步日记',
        ['🏃‍♀️', '🎖️', '🌅'], 5672, 342, 156, true),
      PostData.create('3', '🧔', '营养师王博士', true, '1小时前',
        '运动后的黄金30分钟补充指南：\n\n✅ 优质蛋白质 20-30g\n✅ 碳水化合物 40-60g\n✅ 水分补充 500ml以上\n\n推荐组合：香蕉+蛋白粉+牛奶，简单又有效！',
        [], 1823, 97, 234, false),
      PostData.create('4', '👱‍♀️', '瑜伽导师Anna', true, '2小时前',
        '早安～分享今天的晨间瑜伽序列：\n\n1. 猫牛式 x10\n2. 下犬式 30秒\n3. 战士一式 每边30秒\n4. 三角式 每边30秒\n5. 婴儿式 1分钟\n\n每天10分钟，唤醒身体活力✨',
        ['🧘‍♀️', '🌸'], 3421, 156, 567, false),
      PostData.create('5', '🧑‍💻', '程序员健身日记', false, '3小时前',
        '作为一个996的程序员，分享我的碎片化健身方案：\n\n⏰ 早起15分钟做拉伸\n⏰ 午休时间快走20分钟\n⏰ 晚上睡前10分钟核心训练\n\n坚持3个月，体重降了8斤，精神状态好了很多！',
        ['💻', '🏃'], 8934, 423, 1234, true)
    ]
  }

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
        .margin({ right: 16, bottom: 80 })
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
          ForEach(this.posts, (post: PostData) => {
            PostCard({
              post: post,
              currentBreakpoint: this.currentBreakpoint
            })
              .margin({ top: this.currentBreakpoint === BreakpointType.LG ? 12 : 0 })
              .border(this.currentBreakpoint === BreakpointType.LG ? {} : {
                width: { bottom: 1 },
                color: '#F3F4F6'
              })
          })
        }
        .margin({ top: 12 })

        // 加载更多
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color('#14B8A6')

          Text('加载更多...')
            .fontSize(13)
            .fontColor('#9CA3AF')
            .margin({ left: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 20, bottom: this.currentBreakpoint === BreakpointType.LG ? 20 : 80 })
      }
      .width('100%')
      .padding(this.currentBreakpoint === BreakpointType.LG ? { top: 0 } : { top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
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
          })

          Text('查看更多话题')
            .fontSize(13)
            .fontColor('#14B8A6')
            .margin({ top: 12 })
            .width('100%')
            .textAlign(TextAlign.Center)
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

              Text('关注')
                .fontSize(13)
                .fontColor('#14B8A6')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .border({
                  width: 1,
                  color: '#14B8A6'
                })
                .borderRadius(Constants.RADIUS_FULL)
            }
            .width('100%')
            .margin({ bottom: 16 })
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

class LocalRecommendUser {
  avatarIcon: string = ''
  userName: string = ''
  followersCount: string = ''

  constructor(avatarIcon: string, userName: string, followersCount: string) {
    this.avatarIcon = avatarIcon
    this.userName = userName
    this.followersCount = followersCount
  }
}
