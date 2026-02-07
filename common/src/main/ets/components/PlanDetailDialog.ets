import { BreakpointType } from '../utils/BreakpointSystem';
import { Constants } from '../constants/Constants';
import { PlanData } from '../model/PlanData';

@CustomDialog
export struct PlanDetailDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  
  plan: PlanData = new PlanData()
  
  onJoin: () => void = () => {}

  build() {
    Column() {
      // 头部背景
      Stack({ alignContent: Alignment.TopEnd }) {
        Row()
          .width('100%')
          .height(180)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [[this.plan.gradientColors[0], 0], [this.plan.gradientColors[1], 1]]
          })
          .borderRadius({ topLeft: Constants.RADIUS_LG, topRight: Constants.RADIUS_LG })

        // 关闭按钮
        Image($r('sys.media.ohos_ic_public_cancel'))
          .width(24)
          .height(24)
          .fillColor('rgba(255, 255, 255, 0.8)')
          .margin(16)
          .onClick(() => {
            this.controller.close()
          })
      }
      .width('100%')
      .height(180)

      // 内容区域
      Column() {
        // 图标与标题
        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text(this.plan.icon)
              .fontSize(32)
          }
          .width(72)
          .height(72)
          .borderRadius(20)
          .backgroundColor(Color.White)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)', offsetY: 4 })
          .margin({ top: -36 }) // 向上浮动

          Column() {
            Text(this.plan.title)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')

            Row() {
              Text(this.plan.duration)
                .fontSize(13)
                .fontColor('#6B7280')
                .margin({ right: 8 })

              Text(this.plan.difficulty)
                .fontSize(13)
                .fontColor('#6B7280')
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .backgroundColor('#F3F4F6')
                .borderRadius(4)
            }
            .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16, top: 8 })
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 24, right: 24 })
        .alignItems(VerticalAlign.Top)

        // 描述
        Text(this.plan.description)
          .fontSize(14)
          .fontColor('#4B5563')
          .lineHeight(22)
          .margin({ top: 16 })
          .padding({ left: 24, right: 24 })

        // 特性标签
        if (this.plan.features && this.plan.features.length > 0) {
           Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.plan.features, (feature: string) => {
              Text(feature)
                .fontSize(12)
                .fontColor('#14B8A6')
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .backgroundColor('#F0FDFA')
                .borderRadius(Constants.RADIUS_FULL)
                .margin({ right: 8, bottom: 8 })
            })
          }
          .width('100%')
          .padding({ left: 24, right: 24, top: 16 })
        }

        // 课表预览 (Mock)
        Text('计划大纲')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .width('100%')
          .padding({ left: 24, top: 24, bottom: 12 })

        Scroll() {
          Column() {
            ForEach([1, 2, 3, 4], (week: number) => {
              Row() {
                Text(`第 ${week} 周`)
                  .fontSize(14)
                  .fontColor('#9CA3AF')
                  .width(60)

                Column() {
                  Text(week === 1 ? '基础适应期 - 激活身体' : week === 2 ? '力量进阶 - 提升负荷' : '强化训练 - 突破瓶颈')
                    .fontSize(14)
                    .fontColor('#374151')
                }
                .layoutWeight(1)
                .padding({ left: 12 })
                .border({ width: { left: 2 }, color: '#E5E7EB' })
              }
              .width('100%')
              .margin({ bottom: 16 })
            })
          }
          .padding({ left: 24, right: 24 })
        }
        .height(150)
        
        // 底部按钮
        Button('加入计划')
          .width('90%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor('#14B8A6')
          .borderRadius(Constants.RADIUS_FULL)
          .margin({ top: 16, bottom: 24 })
          .shadow({ radius: 8, color: 'rgba(20, 184, 166, 0.3)', offsetY: 4 })
          .onClick(() => {
            this.onJoin()
            this.controller.close()
          })
      }
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 480 : '100%')
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
    .clip(true)
  }
}