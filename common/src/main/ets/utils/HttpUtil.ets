import axios, { AxiosInstance, AxiosResponse, AxiosError, InternalAxiosRequestConfig } from '@ohos/axios';
import { Constants } from '../constants/Constants';

/**
 * 网络请求工具类
 */
export class HttpUtil {
  private static caiyunClient: AxiosInstance;
  private static gaodeClient: AxiosInstance;

  /**
   * 获取彩云天气 API 客户端
   */
  public static getCaiyunClient(): AxiosInstance {
    if (!HttpUtil.caiyunClient) {
      HttpUtil.caiyunClient = axios.create({
        baseURL: Constants.API_CAIYUN_BASE_URL,
        timeout: 10000,
        headers: {
          'Content-Type': 'application/json'
        }
      });

      // 请求拦截器
      HttpUtil.caiyunClient.interceptors.request.use(
        (config: InternalAxiosRequestConfig) => {
          // 彩云天气 Token 通常放在 URL Path 中，此处可用于打印日志或添加通用 Header
          // console.info(`[Caiyun Request] ${config.url}`);
          return config;
        },
        (error: AxiosError) => {
          return Promise.reject(error);
        }
      );

      // 响应拦截器
      HttpUtil.caiyunClient.interceptors.response.use(
        (response: AxiosResponse) => {
          // 这里可以统一处理 status != 'ok' 的情况，但为了灵活性暂且返回完整 response
          return response;
        },
        (error: AxiosError) => {
          console.error(`[Caiyun Error] ${error.message}`);
          return Promise.reject(error);
        }
      );
    }
    return HttpUtil.caiyunClient;
  }

  /**
   * 获取高德地图 API 客户端
   */
  public static getGaodeClient(): AxiosInstance {
    if (!HttpUtil.gaodeClient) {
      HttpUtil.gaodeClient = axios.create({
        baseURL: Constants.API_GAODE_BASE_URL,
        timeout: 10000
      });

      HttpUtil.gaodeClient.interceptors.request.use(
        (config: InternalAxiosRequestConfig) => {
          // 高德 API 需要 Key，通常作为 query 参数
          // 这里可以统一添加 key 参数，但 axios params 合并需要注意
          if (!config.params) {
            config.params = {};
          }
          config.params['key'] = Constants.API_GAODE_KEY;
          return config;
        },
        (error: AxiosError) => {
          return Promise.reject(error);
        }
      );

      HttpUtil.gaodeClient.interceptors.response.use(
        (response: AxiosResponse) => {
          return response;
        },
        (error: AxiosError) => {
          console.error(`[Gaode Error] ${error.message}`);
          return Promise.reject(error);
        }
      );
    }
    return HttpUtil.gaodeClient;
  }
}
