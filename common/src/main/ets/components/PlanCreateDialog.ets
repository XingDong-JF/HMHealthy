import { Constants } from '../constants/Constants';
import { BreakpointType } from '../utils/BreakpointSystem';

@CustomDialog
export struct PlanCreateDialog {
  controller: CustomDialogController
  @StorageProp('currentBreakpoint') currentBreakpoint: BreakpointType = BreakpointType.SM
  
  onConfirm: (title: string, description: string, weeks: number, colors: string[]) => void = () => {}

  @State title: string = ''
  @State description: string = ''
  @State weeks: number = 4
  @State selectedColorIndex: number = 0

  private readonly colorOptions: string[][] = [
    ['#F97316', '#EF4444'], // Orange Red
    ['#3B82F6', '#6366F1'], // Blue Indigo
    ['#14B8A6', '#10B981'], // Teal Emerald
    ['#A855F7', '#EC4899']  // Purple Pink
  ]

  build() {
    Column() {
      Text('创建新计划')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ bottom: 20 })

      // 标题输入
      TextInput({ placeholder: '计划名称 (如: 晨间跑步)' })
        .width('100%')
        .height(48)
        .margin({ bottom: 12 })
        .onChange((value) => {
          this.title = value
        })

      // 描述输入
      TextArea({ placeholder: '计划描述 (可选)' })
        .width('100%')
        .height(80)
        .margin({ bottom: 12 })
        .onChange((value) => {
          this.description = value
        })

      // 周期选择
      Row() {
        Text(`计划周期: ${this.weeks}周`)
          .fontSize(14)
          .fontColor('#4B5563')
        
        Slider({
          value: this.weeks,
          min: 1,
          max: 12,
          step: 1,
          style: SliderStyle.OutSet
        })
        .layoutWeight(1)
        .onChange((value) => {
          this.weeks = value
        })
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 颜色选择
      Text('选择主题色')
        .fontSize(14)
        .fontColor('#4B5563')
        .width('100%')
        .margin({ bottom: 8 })

      Row() {
        ForEach(this.colorOptions, (colors: string[], index: number) => {
          Circle()
            .width(32)
            .height(32)
            .fill(colors[0]) // 使用主色
            .stroke(this.selectedColorIndex === index ? '#1F2937' : Color.Transparent)
            .strokeWidth(2)
            .margin({ right: 12 })
            .onClick(() => {
              this.selectedColorIndex = index
            })
        })
      }
      .width('100%')
      .margin({ bottom: 24 })

      // 按钮
      Row() {
        Button('取消')
          .layoutWeight(1)
          .backgroundColor('#F3F4F6')
          .fontColor('#4B5563')
          .margin({ right: 12 })
          .onClick(() => {
            this.controller.close()
          })

        Button('创建')
          .layoutWeight(1)
          .backgroundColor('#14B8A6')
          .fontColor(Color.White)
          .enabled(this.title.length > 0)
          .onClick(() => {
            if (this.title.length > 0) {
              this.onConfirm(this.title, this.description, this.weeks, this.colorOptions[this.selectedColorIndex])
              this.controller.close()
            }
          })
      }
      .width('100%')
    }
    .width(this.currentBreakpoint === BreakpointType.LG ? 400 : '90%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(Constants.RADIUS_LG)
  }
}
