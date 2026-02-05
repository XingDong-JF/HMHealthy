import { Constants } from '../constants/Constants';
import { HttpUtil } from '../utils/HttpUtil';
import { DailyResponse, GaodeResponse, RealtimeResponse } from '../model/WeatherModel';
import { AxiosResponse } from '@ohos/axios';

export class WeatherApi {
  /**
   * 获取实时天气
   * @param lng 经度
   * @param lat 纬度
   */
  static async getRealtime(lng: string, lat: string): Promise<RealtimeResponse> {
    try {
      const response: AxiosResponse<RealtimeResponse, null> = await HttpUtil.getCaiyunClient().get<RealtimeResponse, AxiosResponse<RealtimeResponse, null>, null>(
        `v2.5/${Constants.API_CAIYUN_TOKEN}/${lng},${lat}/realtime.json`
      );
      return response.data;
    } catch (error) {
      console.error('WeatherApi getRealtime error:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 获取天气预报
   * @param lng 经度
   * @param lat 纬度
   */
  static async getDaily(lng: string, lat: string): Promise<DailyResponse> {
    try {
      const response: AxiosResponse<DailyResponse, null> = await HttpUtil.getCaiyunClient().get<DailyResponse, AxiosResponse<DailyResponse, null>, null>(
        `v2.5/${Constants.API_CAIYUN_TOKEN}/${lng},${lat}/daily.json?lang=zh_CN`
      );
      return response.data;
    } catch (error) {
      console.error('WeatherApi getDaily error:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 逆地理编码（经纬度 -> 地址）
   * @param lng 经度
   * @param lat 纬度
   */
  static async getAddress(lng: string, lat: string): Promise<GaodeResponse> {
    try {
      const response: AxiosResponse<GaodeResponse, null> = await HttpUtil.getGaodeClient().get<GaodeResponse, AxiosResponse<GaodeResponse, null>, null>(
        `v3/geocode/regeo?location=${lng},${lat}`
      );
      return response.data;
    } catch (error) {
      console.error('WeatherApi getAddress error:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }
}
