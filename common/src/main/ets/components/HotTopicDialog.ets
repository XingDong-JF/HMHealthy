import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';

@CustomDialog
export struct HotTopicDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  private topics: string[] = [
    '#跑步打卡', '#健身干货', '#减脂餐', '#瑜伽日常',
    '#马拉松训练', '#增肌指南', '#户外徒步', '#普拉提',
    '#健康饮食', '#运动装备', '#晨跑', '#夜跑',
    '#冥想放松', '#核心力量', '#体态矫正', '#运动康复'
  ]
  onTopicClick: (topic: string) => void = () => {}

  build() {
    Column() {
      Row() {
        Text('热门话题')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        
        Blank()

        Text('关闭')
          .fontSize(14)
          .fontColor('#9CA3AF')
          .onClick(() => {
            this.controller.close()
          })
      }
      .width('100%')
      .margin({ bottom: 20 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.topics, (topic: string) => {
          Text(topic)
            .fontSize(14)
            .fontColor('#14B8A6')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor('#F0FDFA')
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ right: 12, bottom: 12 })
            .onClick(() => {
              this.onTopicClick(topic)
              this.controller.close()
            })
        })
      }
    }
    .padding(24)
    .width(this.currentBreakpoint === BreakpointType.LG ? '500vp' : '90%')
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
  }
}
