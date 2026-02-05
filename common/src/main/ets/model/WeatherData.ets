/**
 * 天气数据模型
 */

/**
 * 天气状况枚举
 */
export enum WeatherCondition {
  SUNNY = 'sunny',
  CLOUDY = 'cloudy',
  RAINY = 'rainy',
  SNOWY = 'snowy',
  FOGGY = 'foggy',
  WINDY = 'windy',
  STORMY = 'stormy'
}

/**
 * 空气质量等级
 */
export enum AirQualityEnum {
  EXCELLENT = '优',
  GOOD = '良',
  MODERATE = '中',
  POOR = '差',
  VERY_POOR = '很差'
}

/**
 * 天气数据
 */
@Observed
export class WeatherData {
  location: string = '深圳市 南山区'
  temperature: number = 26
  condition: WeatherCondition = WeatherCondition.SUNNY
  conditionText: string = '晴朗'
  humidity: number = 65
  windSpeed: number = 3.2
  uvIndex: string = '中等'
  // 改为 string 类型以兼容 API 返回的原始字符串，或者在 API 层转换
  airQuality: string = '优' 
  // 改为 public 属性，移除 get/set 以允许直接赋值
  exerciseAdvice: string = '适宜户外运动'
  // 改为 public 属性，移除 get/set 以允许直接赋值
  temperatureDisplay: string = '26°C'

  // 未来几小时预报
  hourlyForecast: HourlyWeather[] = []

  constructor() {}

  // 移除 computed property，改为方法或直接在 API 调用处赋值
  getConditionIcon(): Resource {
    switch (this.condition) {
      case WeatherCondition.SUNNY:
        return $r('app.media.ic_clear_day')
      case WeatherCondition.CLOUDY:
        return $r('app.media.ic_cloudy')
      case WeatherCondition.RAINY:
        return $r('app.media.ic_moderate_rain')
      case WeatherCondition.SNOWY:
        return $r('app.media.ic_moderate_snow')
      default:
        return $r('app.media.ic_clear_day')
    }
  }
}

/**
 * 小时天气预报
 */
export interface HourlyWeather {
  hour: string
  temperature: number
  condition: WeatherCondition
  icon: Resource
}
