import geoLocationManager from '@ohos.geoLocationManager';

export class LocationUtil {
  /**
   * 获取当前位置
   */
  static async getCurrentLocation(): Promise<geoLocationManager.Location | null> {
    try {
      const requestInfo: geoLocationManager.CurrentLocationRequest = {
        'priority': geoLocationManager.LocationRequestPriority.FIRST_FIX,
        'scenario': geoLocationManager.LocationRequestScenario.UNSET,
        'maxAccuracy': 0
      };
      const location = await geoLocationManager.getCurrentLocation(requestInfo);
      return location;
    } catch (err) {
      console.error(`getCurrentLocation failed, code is ${err.code}, message is ${err.message}`);
      // 错误码 3301100 表示位置开关未打开
      if (err.code === 3301100) {
         // 在真实场景中，这里应该弹窗提示用户去设置打开位置开关
         // 暂时返回 null，UI 层保持默认数据
      }
      return null;
    }
  }
}
