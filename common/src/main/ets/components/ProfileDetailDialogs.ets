import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';
import { UserData } from '../model/UserData';
import { SocialRepository } from '../db/SocialRepository';
import { PostData, FollowedUser } from '../model/SocialData';
import { PlanData, PlanRecord } from '../model/PlanData';
import { PlanRepository } from '../db/PlanRepository';
import { HealthRepository } from '../db/HealthRepository';

@CustomDialog
export struct MyDataDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @Link userData: UserData
  @State healthScore: number = 0
  @State healthLevelColor: string = '#9CA3AF'

  async aboutToAppear() {
    try {
      const score = await HealthRepository.getYesterdayScore()
      // 尝试获取今日快照中的分数，如果没有则用昨日的
      const trend = await HealthRepository.getHealthTrend(1)
      if (trend.snapshots.length > 0) {
        this.healthScore = trend.snapshots[0].totalScore
      } else if (score >= 0) {
        this.healthScore = score
      }
      // 设置颜色
      if (this.healthScore >= 80) this.healthLevelColor = '#22C55E'
      else if (this.healthScore >= 60) this.healthLevelColor = '#3B82F6'
      else if (this.healthScore >= 40) this.healthLevelColor = '#F59E0B'
      else this.healthLevelColor = '#EF4444'
    } catch (e) {
      // 加载失败保持默认值
    }
  }

  build() {
    Column() {
      // Safe Area Spacer
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }
      
      Row() {
        Text('我的数据')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick((): void => this.controller.close())
      }
      .width('100%')
      .padding(20)
      
      Scroll() {
        Column() {
          // 核心指标 - 环形进度展示
          Row() {
            Stack({ alignContent: Alignment.Center }) {
              Progress({ value: this.healthScore, total: 100, type: ProgressType.Ring })
                .width(120)
                .height(120)
                .color(this.healthLevelColor)
                .style({ strokeWidth: 10 })
              
              Column() {
                Text(this.healthScore.toString())
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                Text('健康评分')
                  .fontSize(12)
                  .fontColor('#9CA3AF')
              }
            }
            .margin({ right: 24 })

            Column() {
              this.StatRow('🔥 消耗', `${this.userData.stats.totalCalories}`, '千卡')
              Divider().margin({ top: 12, bottom: 12 })
              this.StatRow('⏱️ 时长', `${this.userData.stats.totalDuration}`, '分钟')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#F0FDFA')
          .borderRadius(Constants.RADIUS_LG)

          // 详细数据网格
          Text('详细统计')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .margin({ top: 24, bottom: 12 })

          Grid() {
            GridItem() { this.DetailCard('📅', '坚持天数', `${this.userData.stats.exerciseDays}`, '天', '#FFF7ED', '#F97316') }
            GridItem() { this.DetailCard('🏃', '总里程', `${this.userData.stats.totalKilometers}`, '公里', '#EFF6FF', '#3B82F6') }
            GridItem() { this.DetailCard('🏅', '勋章总数', `${this.userData.stats.totalMedals}`, '枚', '#FEFCE8', '#EAB308') }
            GridItem() { this.DetailCard('📝', '发布动态', `${this.userData.stats.postsCount}`, '条', '#F3E8FF', '#A855F7') }
          }
          .columnsTemplate('1fr 1fr')
          .rowsGap(12)
          .columnsGap(12)
          .height(220)
        }
        .padding({ left: 20, right: 20, bottom: 20 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder
  StatRow(label: string, value: string, unit: string) {
    Row() {
      Text(label).fontSize(14).fontColor('#6B7280')
      Blank()
      Row() {
        Text(value).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F2937')
        Text(unit).fontSize(12).fontColor('#9CA3AF').margin({ left: 4 })
      }
    }
    .width('100%')
  }

  @Builder
  DetailCard(icon: string, title: string, value: string, unit: string, bgColor: string, iconColor: string) {
    Column() {
      Row() {
        Text(icon).fontSize(20)
        Blank()
        Text(value)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(unit)
        .fontSize(12)
        .fontColor('#9CA3AF')
        .alignSelf(ItemAlign.End)
        .margin({ top: 2 })

      Text(title)
        .fontSize(14)
        .fontColor('#4B5563')
        .margin({ top: 12 })
    }
    .width('100%')
    .height(100)
    .padding(16)
    .backgroundColor(bgColor)
    .borderRadius(Constants.RADIUS_MD)
    .alignItems(HorizontalAlign.Start)
    .shadow({ radius: 2, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
  }
}

@CustomDialog
export struct MyGoalsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }
      Row() {
        Text('我的目标')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick((): void => this.controller.close())
      }
      .width('100%')
      .padding(20)
      
      Scroll() {
        Column() {
          this.GoalCard('每周跑步3次', '2/3', 66, '🏃', '#14B8A6')
          this.GoalCard('消耗2000千卡/周', '1200/2000', 60, '🔥', '#F97316')
          this.GoalCard('体重目标 65kg', '当前 68.5kg', 20, '⚖️', '#8B5CF6')
          this.GoalCard('每日饮水 2000ml', '1500/2000', 75, '💧', '#3B82F6')
        }
        .padding({ left: 20, right: 20, bottom: 20 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 450 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 550 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder
  GoalCard(title: string, progressText: string, percent: number, icon: string, color: string) {
    Column() {
      Row() {
        Text(icon)
          .fontSize(24)
          .padding(10)
          .backgroundColor(color + '20') // 20% opacity
          .borderRadius(12)
        
        Column() {
          Text(title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
          Text(progressText)
            .fontSize(13)
            .fontColor('#6B7280')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)

        Text(`${percent}%`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
      }
      .width('100%')
      
      Progress({ value: percent, total: 100, type: ProgressType.Linear })
        .color(color)
        .width('100%')
        .height(8)
        .margin({ top: 16 })
        .style({ strokeWidth: 8, enableSmoothEffect: true })
    }
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 4 })
    .margin({ bottom: 16 })
    .border({ width: 1, color: '#F3F4F6' })
  }
}

@CustomDialog
export struct ExerciseRecordsDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State records: PlanRecord[] = []

  async aboutToAppear() {
    this.records = await PlanRepository.getPlanRecords()
  }

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) {
        Blank().height(38)
      }
      Row() {
        Text('运动记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick((): void => this.controller.close())
      }
      .width('100%')
      .padding(20)

      if (this.records.length === 0) {
        Column() {
          Text('暂无运动记录').fontSize(14).fontColor('#9CA3AF').margin({ top: 50 })
        }
        .width('100%').height(200).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ListItem() {
            Text('历史打卡')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#9CA3AF')
              .padding({ left: 16, top: 8, bottom: 8 })
              .width('100%')
              .backgroundColor('#F9FAFB')
          }
          
          ForEach(this.records, (record: PlanRecord) => {
            ListItem() {
              this.RecordItem(
                `${record.date.getFullYear()}/${record.date.getMonth()+1}/${record.date.getDate()}`, 
                record.planTitle, 
                `${record.duration}`, 
                '分钟', 
                `${record.calories} 千卡`, 
                PlanRepository.getIconForTitle(record.planTitle)
              )
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 450 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }

  @Builder
  RecordItem(time: string, type: string, val1: string, unit1: string, val2: string, icon: string) {
    Row() {
      // 图标列
      Column() {
        Text(icon).fontSize(24)
      }
      .width(48)
      .height(48)
      .backgroundColor('#F3F4F6')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .margin({ right: 16 })

      // 内容列
      Column() {
        Row() {
          Text(type)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
          Blank()
          Row() {
            Text(val1)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
            Text(unit1)
              .fontSize(12)
              .fontColor('#6B7280')
              .margin({ left: 2, top: 4 })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Row() {
          Text(time)
            .fontSize(12)
            .fontColor('#9CA3AF')
          Blank()
          Text(val2)
            .fontSize(13)
            .fontColor('#6B7280')
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .border({ width: { bottom: 1 }, color: '#F3F4F6' })
  }
}

@CustomDialog
export struct MyFollowingDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State followingList: FollowedUser[] = []

  async aboutToAppear() {
    this.followingList = await SocialRepository.getFollowedUsers()
  }

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('我的关注')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick((): void => this.controller.close())
      }
      .width('100%').padding(20)

      if (this.followingList.length === 0) {
        Column() {
          Text('暂无关注').fontSize(14).fontColor('#9CA3AF').margin({ top: 50 })
        }
        .width('100%').height(200).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.followingList, (user: FollowedUser) => {
            ListItem() {
              Row() {
                Text(user.avatar).fontSize(40)
                  .width(50).height(50).textAlign(TextAlign.Center)
                  .backgroundColor('#F3F4F6').borderRadius(25)
                
                Column() {
                  Text(user.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1F2937')
                  Text(user.bio).fontSize(12).fontColor('#9CA3AF').maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

                Button('已关注')
                  .fontSize(12)
                  .fontColor('#6B7280')
                  .backgroundColor('#F3F4F6')
                  .height(28)
                  .padding({ left: 12, right: 12 })
              }
              .width('100%').padding(16).border({ width: { bottom: 1 }, color: '#F3F4F6' })
            }
          })
        }
        .width('100%').layoutWeight(1)
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 450 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }
}

@CustomDialog
export struct MyFavoritesDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State bookmarkedPosts: PostData[] = []

  async aboutToAppear() {
    this.bookmarkedPosts = await SocialRepository.getBookmarkedPosts()
  }

  build() {
    Column() {
      if (this.currentBreakpoint !== BreakpointType.LG) { Blank().height(38) }
      Row() {
        Text('我的收藏')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('✕')
          .fontSize(20)
          .fontColor('#9CA3AF')
          .onClick((): void => this.controller.close())
      }
      .width('100%').padding(20)

      if (this.bookmarkedPosts.length === 0) {
        Column() {
          Text('暂无收藏内容').fontSize(14).fontColor('#9CA3AF').margin({ top: 50 })
        }
        .width('100%').height(200).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.bookmarkedPosts, (post: PostData) => {
            ListItem() {
              Column() {
                Row() {
                  Text(post.avatar).fontSize(32).width(40).height(40).textAlign(TextAlign.Center).backgroundColor('#F3F4F6').borderRadius(20)
                  Column() {
                    Text(post.name).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F2937')
                    Text(post.time).fontSize(12).fontColor('#9CA3AF').margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start).margin({ left: 12 })
                }
                .width('100%')

                Text(post.content)
                  .fontSize(14)
                  .fontColor('#374151')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 12, bottom: 12 })
                  .width('100%')

                Row() {
                  Text(`❤️ ${post.likes}`).fontSize(12).fontColor('#9CA3AF').margin({ right: 16 })
                  Text(`💬 ${post.comments}`).fontSize(12).fontColor('#9CA3AF')
                  Blank()
                  Text('查看详情 >').fontSize(12).fontColor('#14B8A6')
                }
                .width('100%')
              }
              .padding(16)
              .backgroundColor(Color.White)
              .margin({ bottom: 8 })
              .borderRadius(8)
              .shadow({ radius: 2, color: 'rgba(0,0,0,0.05)', offsetY: 1 })
            }
          })
        }
        .width('100%').layoutWeight(1).padding(16).backgroundColor('#F9FAFB')
      }
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 500 : '100%')
    .height(this.currentBreakpoint === BreakpointType.LG ? 600 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(this.currentBreakpoint === BreakpointType.LG ? Constants.RADIUS_LG : 0)
  }
}
