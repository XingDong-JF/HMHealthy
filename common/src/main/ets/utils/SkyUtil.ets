/**
 * 天气图标映射工具类
 */
export class SkyUtil {
  /**
   * 获取天气图标
   * @param skycon 天气代码
   */
  static getIcon(skycon: string): Resource {
    switch (skycon) {
      case 'CLEAR_DAY': return $r('app.media.ic_clear_day');
      case 'CLEAR_NIGHT': return $r('app.media.ic_clear_night');
      case 'PARTLY_CLOUDY_DAY': return $r('app.media.ic_partly_cloud_day');
      case 'PARTLY_CLOUDY_NIGHT': return $r('app.media.ic_partly_cloud_night');
      case 'CLOUDY': return $r('app.media.ic_cloudy');
      case 'WIND': return $r('app.media.ic_cloudy'); // 暂用 cloudy 替代
      case 'LIGHT_RAIN': return $r('app.media.ic_light_rain');
      case 'MODERATE_RAIN': return $r('app.media.ic_moderate_rain');
      case 'HEAVY_RAIN': return $r('app.media.ic_heavy_rain');
      case 'STORM_RAIN': return $r('app.media.ic_storm_rain');
      case 'THUNDER_SHOWER': return $r('app.media.ic_thunder_shower');
      case 'SLEET': return $r('app.media.ic_sleet');
      case 'LIGHT_SNOW': return $r('app.media.ic_light_snow');
      case 'MODERATE_SNOW': return $r('app.media.ic_moderate_snow');
      case 'HEAVY_SNOW': return $r('app.media.ic_heavy_snow');
      case 'STORM_SNOW': return $r('app.media.ic_heavy_snow'); // 暂用 heavy_snow
      case 'HAIL': return $r('app.media.ic_hail');
      case 'LIGHT_HAZE': return $r('app.media.ic_light_haze');
      case 'MODERATE_HAZE': return $r('app.media.ic_moderate_haze');
      case 'HEAVY_HAZE': return $r('app.media.ic_heavy_haze');
      case 'FOG': return $r('app.media.ic_fog');
      case 'DUST': return $r('app.media.ic_fog'); // 暂用 fog
      default: return $r('app.media.ic_clear_day');
    }
  }

  /**
   * 获取天气背景图
   * @param skycon 天气代码
   */
  static getBg(skycon: string): Resource {
    switch (skycon) {
      case 'CLEAR_DAY': return $r('app.media.bg_clear_day');
      case 'CLEAR_NIGHT': return $r('app.media.bg_clear_night');
      case 'PARTLY_CLOUDY_DAY': return $r('app.media.bg_partly_cloudy_day');
      case 'PARTLY_CLOUDY_NIGHT': return $r('app.media.bg_partly_cloudy_night');
      case 'CLOUDY': return $r('app.media.bg_cloudy');
      case 'WIND': return $r('app.media.bg_wind');
      case 'LIGHT_RAIN': 
      case 'MODERATE_RAIN': 
      case 'HEAVY_RAIN': 
      case 'STORM_RAIN': 
      case 'THUNDER_SHOWER': 
      case 'SLEET': return $r('app.media.bg_rain');
      case 'LIGHT_SNOW': 
      case 'MODERATE_SNOW': 
      case 'HEAVY_SNOW': 
      case 'STORM_SNOW': 
      case 'HAIL': return $r('app.media.bg_snow');
      case 'LIGHT_HAZE': 
      case 'MODERATE_HAZE': 
      case 'HEAVY_HAZE': 
      case 'FOG': 
      case 'DUST': return $r('app.media.bg_fog');
      default: return $r('app.media.bg_clear_day');
    }
  }

  /**
   * 获取天气中文描述
   * @param skycon 天气代码
   */
  static getDesc(skycon: string): string {
    switch (skycon) {
      case 'CLEAR_DAY': return '晴（白天）';
      case 'CLEAR_NIGHT': return '晴（夜间）';
      case 'PARTLY_CLOUDY_DAY': return '多云（白天）';
      case 'PARTLY_CLOUDY_NIGHT': return '多云（夜间）';
      case 'CLOUDY': return '阴';
      case 'WIND': return '大风';
      case 'LIGHT_RAIN': return '小雨';
      case 'MODERATE_RAIN': return '中雨';
      case 'HEAVY_RAIN': return '大雨';
      case 'STORM_RAIN': return '暴雨';
      case 'THUNDER_SHOWER': return '雷阵雨';
      case 'SLEET': return '雨夹雪';
      case 'LIGHT_SNOW': return '小雪';
      case 'MODERATE_SNOW': return '中雪';
      case 'HEAVY_SNOW': return '大雪';
      case 'STORM_SNOW': return '暴雪';
      case 'HAIL': return '冰雹';
      case 'LIGHT_HAZE': return '轻度雾霾';
      case 'MODERATE_HAZE': return '中度雾霾';
      case 'HEAVY_HAZE': return '重度雾霾';
      case 'FOG': return '雾';
      case 'DUST': return '浮尘';
      case 'SAND': return '沙尘';
      default: return '晴';
    }
  }
}
