/**
 * 彩云天气 API 响应结构
 */
export interface CaiyunBaseResponse<T> {
  status: string;
  result?: T;
  places?: T; // 搜索接口返回的是 places 数组，结构略有不同，这里做泛型适配可能不够完美，实际使用时可分开定义
}

// --- 搜索接口 ---
export interface PlaceResponse {
  status: string;
  places: Place[];
}

export interface Place {
  name: string;
  formatted_address: string;
  location: Location;
}

export interface Location {
  lng: string;
  lat: string;
}

// --- 实时天气接口 ---
export interface RealtimeResponse {
  status: string;
  result: RealtimeResult;
}

export interface RealtimeResult {
  realtime: Realtime;
}

export interface Realtime {
  temperature: number;
  skycon: string;
  air_quality: AirQuality;
  humidity: number;
  wind: Wind;
  life_index: RealtimeLifeIndex;
}

export interface Wind {
  speed: number;
  direction: number;
}

export interface RealtimeLifeIndex {
  ultraviolet: LifeIndexItem;
  comfort?: LifeIndexItem;
}

export interface LifeIndexItem {
  index: number;
  desc: string;
}

export interface AirQuality {
  aqi: Aqi;
}

export interface Aqi {
  chn: string;
}

// --- 天气预报接口 ---
export interface DailyResponse {
  status: string;
  result: DailyResult;
}

export interface DailyResult {
  daily: Daily;
}

export interface Daily {
  temperature: Temperature[];
  skycon: Skycon[];
  life_index: LifeIndex;
}

export interface Temperature {
  max: number;
  min: number;
}

export interface Skycon {
  value: string;
  date: string;
}

export interface LifeIndex {
  coldRisk: LifeDescription[];
  carWashing: LifeDescription[];
  ultraviolet: LifeDescription[];
  dressing: LifeDescription[];
}

export interface LifeDescription {
  desc: string;
  index?: string; // 某些接口可能返回 index
}

// --- 高德地图接口 ---
export interface GaodeResponse {
  status: string;
  info: string;
  regeocode?: Regeocode;
}

export interface Regeocode {
  formatted_address: string;
  addressComponent: AddressComponent;
}

export interface AddressComponent {
  province: string;
  city: string[] | string; // 高德有时候返回空数组，有时候返回字符串
  district: string;
}
