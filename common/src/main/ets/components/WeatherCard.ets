/**
 * 天气卡片组件
 * 完全还原React原型效果
 */
import { Constants } from '../constants/Constants'
import { WeatherData } from '../model/WeatherData'
import { BreakpointType } from '../utils/BreakpointSystem'

@Component
export struct WeatherCard {
  @ObjectLink weatherData: WeatherData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM

  build() {
    Column() {
      Row() {
        // 左侧信息
        Column() {
          // 位置
          Row() {
            Text('📍')
              .fontSize(14)
            Text(this.weatherData.location)
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.9)')
              .margin({ left: 4 })
          }

          // 温度
          Text(this.weatherData.temperatureDisplay)
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 56 : 40)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Lighter)
            .margin({ top: 8 })

          // 天气状况
          Text(`${this.weatherData.conditionText} · 空气${this.weatherData.airQuality}`)
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        // 右侧太阳图标
        Column() {
          Text('☀️')
            .fontSize(this.currentBreakpoint === BreakpointType.LG ? 72 : 56)

          Text(this.weatherData.exerciseAdvice)
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      // 底部详情
      Row() {
        Text(`湿度: ${this.weatherData.humidity}%`)
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 14 : 13)
          .fontColor(Color.White)

        Text(`风速: ${this.weatherData.windSpeed}m/s`)
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 14 : 13)
          .fontColor(Color.White)

        Text(`UV: ${this.weatherData.uvIndex}`)
          .fontSize(this.currentBreakpoint === BreakpointType.LG ? 14 : 13)
          .fontColor(Color.White)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 16 })
      .padding({ top: 12 })
      .border({
        width: { top: 1 },
        color: 'rgba(255, 255, 255, 0.2)'
      })
    }
    .width('100%')
    .padding(this.currentBreakpoint === BreakpointType.LG ? 24 : 16)
    .borderRadius(Constants.RADIUS_LG)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [['#38BDF8', 0], ['#3B82F6', 1]]
    })
    .shadow({
      radius: 16,
      color: 'rgba(59, 130, 246, 0.3)',
      offsetY: 8
    })
  }
}
