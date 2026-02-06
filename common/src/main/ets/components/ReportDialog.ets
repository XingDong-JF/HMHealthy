import { Constants } from '../constants/Constants'
import { BreakpointType } from '../utils/BreakpointSystem'

@CustomDialog
export struct ReportDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  @State selectedReason: string = ''
  reasons: string[] = ['垃圾广告', '违法违规', '色情低俗', '攻击谩骂', '其他']
  onConfirm: (reason: string) => void = () => {}

  build() {
    Column() {
      Text('举报内容')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24, bottom: 16 })

      List() {
        ForEach(this.reasons, (reason: string) => {
          ListItem() {
            Row() {
              Text(reason)
                .fontSize(16)
                .fontColor('#374151')
                .layoutWeight(1)
              
              Radio({ value: reason, group: 'reportGroup' })
                .checked(this.selectedReason === reason)
                .onChange((isChecked: boolean) => {
                  if (isChecked) {
                    this.selectedReason = reason
                  }
                })
            }
            .width('100%')
            .padding({ top: 12, bottom: 12 })
            .onClick(() => {
              this.selectedReason = reason
            })
          }
        })
      }
      .width('100%')
      .margin({ bottom: 24 })

      Row() {
        Button('取消')
          .backgroundColor('#F3F4F6')
          .fontColor('#374151')
          .layoutWeight(1)
          .margin({ right: 12 })
          .onClick(() => {
            this.controller.close()
          })

        Button('确认举报')
          .backgroundColor(this.selectedReason ? '#EF4444' : '#E5E7EB')
          .fontColor(this.selectedReason ? Color.White : '#9CA3AF')
          .enabled(!!this.selectedReason)
          .layoutWeight(1)
          .onClick(() => {
            if (this.selectedReason) {
              this.onConfirm(this.selectedReason)
              this.controller.close()
            }
          })
      }
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? '400vp' : '90%')
    .padding({ left: 24, right: 24, bottom: 24 })
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_MD)
  }
}
