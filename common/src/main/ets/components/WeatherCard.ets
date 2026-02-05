/**
 * 天气卡片组件
 * 完全还原React原型效果
 */
import { Constants } from '../constants/Constants'
import { WeatherData } from '../model/WeatherData'
import { BreakpointType } from '../utils/BreakpointSystem'
import { WeatherApi } from '../api/WeatherApi'
import { PermissionUtil } from '../utils/PermissionUtil'
import { LocationUtil } from '../utils/LocationUtil'
import common from '@ohos.app.ability.common'
import { Daily } from '../model/WeatherModel'
import { WeatherDetailDialog } from './WeatherDetailDialog'
import { SkyUtil } from '../utils/SkyUtil'

@Component
export struct WeatherCard {
  @ObjectLink weatherData: WeatherData
  @Prop currentBreakpoint: BreakpointType = BreakpointType.SM
  @State isLoading: boolean = false
  @State showDetail: boolean = false
  @State dailyWeather: Daily | null = null
  // 添加当前 skycon 用于获取背景图
  @State currentSkycon: string = 'CLEAR_DAY'
  
  // 自定义弹窗控制器
  dialogController: CustomDialogController | null = null

  async aboutToAppear() {
    this.refreshWeather()
  }

  async refreshWeather() {
    this.isLoading = true
    const context = getContext(this) as common.UIAbilityContext
    const hasPermission = await PermissionUtil.requestPermissions(context, ['ohos.permission.LOCATION', 'ohos.permission.APPROXIMATELY_LOCATION'])
    
    if (hasPermission) {
      const location = await LocationUtil.getCurrentLocation()
      if (location) {
        const lng = location.longitude.toString()
        const lat = location.latitude.toString()
        
        try {
          // 1. 并行请求实时天气和地理位置
          const results = await Promise.all([
            WeatherApi.getRealtime(lng, lat),
            WeatherApi.getAddress(lng, lat)
          ])
          const realtimeRes = results[0]
          const addressRes = results[1]

          // 2. 更新天气数据
          if (realtimeRes.status === 'ok') {
            const rt = realtimeRes.result.realtime
            this.currentSkycon = rt.skycon
            
            this.weatherData.temperature = rt.temperature
            this.weatherData.temperatureDisplay = Math.round(rt.temperature).toString() + '°'
            this.weatherData.conditionText = SkyUtil.getDesc(rt.skycon)
            this.weatherData.airQuality = rt.air_quality.aqi.chn
            
            // 简单的建议逻辑，实际可由AI模块生成
            this.weatherData.exerciseAdvice = this.getExerciseAdvice(rt.skycon, parseInt(rt.air_quality.aqi.chn))
          }

          // 3. 更新地址
          if (addressRes.info === 'OK' && addressRes.regeocode) {
             const component = addressRes.regeocode.addressComponent;
             // 优先显示区/县，其次市
             const district = typeof component.district === 'string' && component.district.length > 0 ? component.district : '';
             const city = typeof component.city === 'string' && component.city.length > 0 ? component.city : '';
             
             // 如果 district 为空，使用 city；如果 city 也为空（少见），使用 province
             this.weatherData.location = district || city || component.province || '未知位置';
          }

          // 4. 预加载/缓存未来天气数据 (点击卡片时直接展示)
          const dailyRes = await WeatherApi.getDaily(lng, lat)
          if (dailyRes.status === 'ok') {
            this.dailyWeather = dailyRes.result.daily
          }

        } catch (e) {
          console.error('Weather refresh failed:', JSON.stringify(e))
        }
      }
    }
    this.isLoading = false
  }

  private getExerciseAdvice(skycon: string, aqi: number): string {
    if (aqi > 150) return '空气不佳，建议室内';
    if (skycon.includes('RAIN')) return '有雨，注意防滑';
    return '天气不错，适合运动';
  }

  showWeatherDialog() {
    if (this.dialogController === null) {
      this.dialogController = new CustomDialogController({
        builder: WeatherDetailDialog({
          dailyWeather: this.dailyWeather,
          currentAddress: this.weatherData.location,
          currentSkycon: this.currentSkycon
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center,
        customStyle: true // 使用自定义样式，去除默认圆角和padding，由组件内部控制
      })
    }
    this.dialogController.open()
  }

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

        // 右侧天气图标
        Column() {
          Image(SkyUtil.getIcon(this.currentSkycon))
            .width(this.currentBreakpoint === BreakpointType.LG ? 72 : 56)
            .height(this.currentBreakpoint === BreakpointType.LG ? 72 : 56)
            .objectFit(ImageFit.Contain)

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
    // 使用图片背景或渐变背景
    .backgroundImage(SkyUtil.getBg(this.currentSkycon))
    .backgroundImageSize(ImageSize.Cover)
    .shadow({
      radius: 16,
      color: 'rgba(59, 130, 246, 0.3)',
      offsetY: 8
    })
    .onClick(() => {
      this.showWeatherDialog()
    })
  }
}
