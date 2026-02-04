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
export enum AirQuality {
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
  airQuality: AirQuality = AirQuality.EXCELLENT
  isSuitableForExercise: boolean = true

  // 未来几小时预报
  hourlyForecast: HourlyWeather[] = []

  constructor() {}

  get conditionIcon(): Resource {
    switch (this.condition) {
      case WeatherCondition.SUNNY:
        return $r('app.media.ic_sunny')
      case WeatherCondition.CLOUDY:
        return $r('app.media.ic_cloudy')
      case WeatherCondition.RAINY:
        return $r('app.media.ic_rainy')
      case WeatherCondition.SNOWY:
        return $r('app.media.ic_snowy')
      default:
        return $r('app.media.ic_sunny')
    }
  }

  get exerciseAdvice(): string {
    if (this.isSuitableForExercise) {
      return '适宜户外运动'
    }
    switch (this.condition) {
      case WeatherCondition.RAINY:
        return '建议室内运动'
      case WeatherCondition.STORMY:
        return '不建议外出运动'
      default:
        return '注意运动安全'
    }
  }

  get temperatureDisplay(): string {
    return `${this.temperature}°C`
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