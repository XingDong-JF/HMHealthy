# HzWeather 天气应用 API 说明文档

## 项目概述

**项目名称**：HzWeather（鸿志天气）  
**版本**：1.0  
**开发平台**：Android Native (Kotlin)  
**架构模式**：MVVM (Model-View-ViewModel)  
**网络框架**：Retrofit 2 + OkHttp 3  
**数据来源**：彩云天气 API + 高德地图 API

---

## 目录

- [API 概览](#api-概览)
- [1. 彩云天气 API](#1-彩云天气-api)
  - [1.1 地点搜索接口](#11-地点搜索接口)
  - [1.2 实时天气接口](#12-实时天气接口)
  - [1.3 天气预报接口](#13-天气预报接口)
- [2. 高德地图 API](#2-高德地图-api)
  - [2.1 逆地理编码接口](#21-逆地理编码接口)
- [3. 数据模型 (DTO)](#3-数据模型-dto)
- [4. Repository 层实现](#4-repository-层实现)
- [5. 配置说明](#5-配置说明)
- [6. 错误处理](#6-错误处理)
- [7. 最佳实践](#7-最佳实践)

---

## API 概览

本项目集成了两大第三方服务 API：

| API 提供商 | 用途 | 基础 URL | 认证方式 |
|----------|------|----------|---------|
| 彩云天气 | 地点搜索、实时天气、天气预报、生活指数 | `https://api.caiyunapp.com/` | Token (路径参数/查询参数) |
| 高德地图 | 逆地理编码（经纬度转地址） | `https://restapi.amap.com/` | API Key (查询参数) |

---

## 1. 彩云天气 API

### 基础信息

- **官方文档**: [https://docs.caiyunapp.com/](https://docs.caiyunapp.com/)
- **Base URL**: `https://api.caiyunapp.com/`
- **Token**: `Q9emjVNcz28xYX2C` (配置在 `MyApplication.TOKEN_CAIYUN`)
- **协议**: HTTPS
- **数据格式**: JSON

---

### 1.1 地点搜索接口

#### 接口描述
根据关键字搜索城市/地点，返回匹配的地点列表及其经纬度信息。

#### 请求信息

**接口定义**
```kotlin
@GET("v2/place?token=${MyApplication.TOKEN_CAIYUN}")
fun searchPlaces(@Query("query") query: String, @Query("lang") lang: String): Call<PlaceResponse>
```

**请求方法**: `GET`

**请求 URL 格式**:
```
https://api.caiyunapp.com/v2/place?token={TOKEN}&query={关键字}&lang={语言}
```

**请求参数**:

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|-------|------|------|------|------|
| token | String | 是 | 彩云天气 API Token | `Q9emjVNcz28xYX2C` |
| query | String | 是 | 搜索关键字 | `北京`、`Beijing` |
| lang | String | 是 | 语言代码 | `zh_CN`(中文) / `en_US`(英文) |

**请求示例**:
```
GET https://api.caiyunapp.com/v2/place?token=Q9emjVNcz28xYX2C&query=北京&lang=zh_CN
```

#### 响应信息

**响应数据结构** (`PlaceResponse`):
```kotlin
data class PlaceResponse(
    val status: String,           // 请求状态: "ok" 表示成功, "ng" 表示失败
    val places: List<Place>       // 地点列表
)

data class Place(
    val name: String,                    // 地点名称
    @SerializedName("formatted_address")
    val address: String,                 // 格式化地址
    val location: Location               // 经纬度
)

data class Location(
    val lng: String,                     // 经度
    val lat: String                      // 纬度
)
```

**响应示例**:
```json
{
  "status": "ok",
  "places": [
    {
      "name": "北京市",
      "formatted_address": "中国北京市",
      "location": {
        "lng": "116.4074",
        "lat": "39.9042"
      }
    }
  ]
}
```

**状态码说明**:
- `status = "ok"`: 请求成功
- `status = "ng"`: 请求失败

---

### 1.2 实时天气接口

#### 接口描述
根据经纬度获取指定位置的实时天气信息，包括温度、天气状况和空气质量指数。

#### 请求信息

**接口定义**
```kotlin
@GET("v2.5/${MyApplication.TOKEN_CAIYUN}/{lng},{lat}/realtime.json")
fun getRealtime(@Path("lng") lng: String, @Path("lat") lat: String): Call<RealtimeResponse>
```

**请求方法**: `GET`

**请求 URL 格式**:
```
https://api.caiyunapp.com/v2.6/{TOKEN}/{经度},{纬度}/realtime.json
```

**路径参数**:

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|-------|------|------|------|------|
| TOKEN | String | 是 | 彩云天气 API Token | `Q9emjVNcz28xYX2C` |
| lng | String | 是 | 经度 | `116.4074` |
| lat | String | 是 | 纬度 | `39.9042` |

**请求示例**:
```
GET https://api.caiyunapp.com/v2.6/Q9emjVNcz28xYX2C/116.4074,39.9042/realtime.json
```

#### 响应信息

**响应数据结构** (`RealtimeResponse`):
```kotlin
data class RealtimeResponse(
    val status: String,                  // 请求状态
    val result: RealtimeResult?          // 实时天气结果
)

data class RealtimeResult(
    val realtime: Realtime               // 实时数据
)

data class Realtime(
    val temperature: Float,              // 温度 (摄氏度)
    val skycon: String,                  // 天气状况代码
    @SerializedName("air_quality")
    val airQuality: AirQuality           // 空气质量
)

data class AirQuality(
    val aqi: Aqi                         // 空气质量指数
)

data class Aqi(
    val chn: String                      // 中国 AQI 标准值
)
```

**天气状况代码 (skycon)**:

| 代码 | 中文说明 | 英文说明 |
|-----|---------|---------|
| CLEAR_DAY | 晴（白天） | Clear Day |
| CLEAR_NIGHT | 晴（夜间） | Clear Night |
| PARTLY_CLOUDY_DAY | 多云（白天） | Partly Cloudy Day |
| PARTLY_CLOUDY_NIGHT | 多云（夜间） | Partly Cloudy Night |
| CLOUDY | 阴 | Cloudy |
| LIGHT_RAIN | 小雨 | Light Rain |
| MODERATE_RAIN | 中雨 | Moderate Rain |
| HEAVY_RAIN | 大雨 | Heavy Rain |
| STORM_RAIN | 暴雨 | Storm Rain |
| FOG | 雾 | Fog |
| WIND | 大风 | Wind |
| LIGHT_HAZE | 轻度雾霾 | Light Haze |
| MODERATE_HAZE | 中度雾霾 | Moderate Haze |
| HEAVY_HAZE | 重度雾霾 | Heavy Haze |
| LIGHT_SNOW | 小雪 | Light Snow |
| MODERATE_SNOW | 中雪 | Moderate Snow |
| HEAVY_SNOW | 大雪 | Heavy Snow |
| STORM_SNOW | 暴雪 | Storm Snow |
| DUST | 浮尘 | Dust |
| SAND | 沙尘 | Sand |
| HAIL | 冰雹 | Hail |

**响应示例**:
```json
{
  "status": "ok",
  "result": {
    "realtime": {
      "temperature": 15.5,
      "skycon": "CLEAR_DAY",
      "air_quality": {
        "aqi": {
          "chn": "42"
        }
      }
    }
  }
}
```

---

### 1.3 天气预报接口

#### 接口描述
根据经纬度获取未来数天的天气预报及生活指数（感冒、穿衣、紫外线、洗车）。

#### 请求信息

**接口定义**
```kotlin
@GET("v2.5/${MyApplication.TOKEN_CAIYUN}/{lng},{lat}/daily.json")
fun getDaily(@Path("lng") lng: String, @Path("lat") lat: String, @Query("lang") lang: String): Call<DailyResponse>
```

**请求方法**: `GET`

**请求 URL 格式**:
```
https://api.caiyunapp.com/v2.5/{TOKEN}/{经度},{纬度}/daily.json?lang={语言}
```

**参数说明**:

| 参数名 | 类型 | 位置 | 必填 | 说明 | 示例 |
|-------|------|------|------|------|------|
| TOKEN | String | Path | 是 | API Token | `Q9emjVNcz28xYX2C` |
| lng | String | Path | 是 | 经度 | `116.4074` |
| lat | String | Path | 是 | 纬度 | `39.9042` |
| lang | String | Query | 是 | 语言 | `zh_CN` / `en_US` |

**请求示例**:
```
GET https://api.caiyunapp.com/v2.5/Q9emjVNcz28xYX2C/116.4074,39.9042/daily.json?lang=zh_CN
```

#### 响应信息

**响应数据结构** (`DailyResponse`):
```kotlin
data class DailyResponse(
    val status: String,                  // 请求状态
    val result: DailyResult?             // 预报结果
)

data class DailyResult(
    val daily: Daily                     // 每日数据
)

data class Daily(
    val temperature: List<Temperature>,  // 温度列表（未来N天）
    val skycon: List<Skycon>,           // 天气状况列表
    @SerializedName("life_index")
    val lifeIndex: LifeIndex            // 生活指数
)

data class Temperature(
    val max: Float,                      // 最高温度
    val min: Float                       // 最低温度
)

data class Skycon(
    val value: String,                   // 天气状况代码
    val date: Date                       // 日期
)

// 生活指数
data class LifeIndex(
    val coldRisk: List<LifeDescription>,    // 感冒指数
    val carWashing: List<LifeDescription>,  // 洗车指数
    val ultraviolet: List<LifeDescription>, // 紫外线指数
    val dressing: List<LifeDescription>     // 穿衣指数
)

data class LifeDescription(
    val desc: String                     // 描述文本
)
```

**响应示例**:
```json
{
  "status": "ok",
  "result": {
    "daily": {
      "temperature": [
        { "max": 20.0, "min": 10.0 },
        { "max": 22.0, "min": 12.0 }
      ],
      "skycon": [
        { "value": "CLEAR_DAY", "date": "2026-02-05T00:00:00.000Z" },
        { "value": "CLOUDY", "date": "2026-02-06T00:00:00.000Z" }
      ],
      "life_index": {
        "coldRisk": [
          { "desc": "感冒少发" }
        ],
        "carWashing": [
          { "desc": "适宜洗车" }
        ],
        "ultraviolet": [
          { "desc": "紫外线强" }
        ],
        "dressing": [
          { "desc": "建议穿薄外套" }
        ]
      }
    }
  }
}
```

---

## 2. 高德地图 API

### 基础信息

- **官方文档**: [https://lbs.amap.com/api/webservice/guide/api/georegeo](https://lbs.amap.com/api/webservice/guide/api/georegeo)
- **Base URL**: `https://restapi.amap.com/`
- **API Key**: `5ecd80661913da37029b30ce71f5fc97` (配置在 `MyApplication.TOKEN_GAODE`)
- **协议**: HTTPS
- **数据格式**: JSON

---

### 2.1 逆地理编码接口

#### 接口描述
根据经纬度坐标，将地理坐标转换为详细的结构化地址信息。

#### 请求信息

**接口定义**
```kotlin
@GET("v3/geocode/regeo")
fun getAddressByLocation(
    @Query("location") locationstr: String,
    @Query("key") key: String = "${MyApplication.TOKEN_GAODE}"
): Call<GaodeResponse>
```

**请求方法**: `GET`

**请求 URL 格式**:
```
https://restapi.amap.com/v3/geocode/regeo?location={经度},{纬度}&key={API_KEY}
```

**请求参数**:

| 参数名 | 类型 | 必填 | 说明 | 示例 |
|-------|------|------|------|------|
| location | String | 是 | 经纬度坐标（格式：经度,纬度） | `116.4074,39.9042` |
| key | String | 是 | 高德 API Key | `5ecd80661913da37029b30ce71f5fc97` |

**请求示例**:
```
GET https://restapi.amap.com/v3/geocode/regeo?location=116.4074,39.9042&key=5ecd80661913da37029b30ce71f5fc97
```

#### 响应信息

**响应数据结构** (`GaodeResponse`):
```kotlin
data class GaodeResponse(
    val info: String,                    // 返回状态: "OK" 表示成功
    val regeocode: Regeocode             // 逆地理编码结果
)

data class Regeocode(
    @SerializedName("formatted_address")
    val address: String                  // 格式化后的地址字符串
)
```

**响应示例**:
```json
{
  "status": "1",
  "info": "OK",
  "regeocode": {
    "formatted_address": "北京市东城区天安门广场",
    "addressComponent": {
      "province": "北京市",
      "city": [],
      "district": "东城区"
    }
  }
}
```

**状态说明**:
- `info = "OK"`: 请求成功
- `info = "NG"`: 请求失败

---

## 3. 数据模型 (DTO)

### 目录结构
```
app/src/main/java/com/zoukx/hzweather01/network/dto/
├── PlaceResponse.kt        # 地点搜索响应
├── RealtimeResponse.kt     # 实时天气响应
├── DailyResponse.kt        # 天气预报响应
└── GaodeResponse.kt        # 高德逆地理编码响应
```

### DTO 设计说明

所有 DTO 类遵循以下设计原则：

1. **数据类 (data class)**: 使用 Kotlin data class 自动生成 `equals()`, `hashCode()`, `toString()` 等方法
2. **JSON 序列化**: 使用 Gson 库的 `@SerializedName` 注解处理字段映射
3. **空安全**: 合理使用可空类型 (`?`) 处理可能缺失的字段
4. **嵌套结构**: 按照 API 响应结构设计层级化的 DTO

### 日期格式配置

在 `RetrofitManager` 中配置了统一的日期格式：

```kotlin
private val gson = GsonBuilder()
    .setDateFormat("yyyy-MM-dd HH:mm:ss")
    .create()
```

---

## 4. Repository 层实现

### 4.1 CaiyunRepository

**文件路径**: `app/src/main/java/com/zoukx/hzweather01/network/respository/CaiyunRepository.kt`

**职责**: 封装彩云天气 API 的所有网络请求

**主要方法**:

#### searchPlaces - 搜索地点
```kotlin
fun searchPlaces(query: String, callback: (PlaceResponse) -> Unit)
```

**参数说明**:
- `query`: 搜索关键字
- `callback`: 回调函数，返回 `PlaceResponse`

**使用示例**:
```kotlin
val caiyunRepository = CaiyunRepository()
caiyunRepository.searchPlaces("北京") { response ->
    if (response.status == "ok") {
        val places = response.places
        // 处理地点列表
    }
}
```

#### getRealtime - 获取实时天气
```kotlin
fun getRealtime(lng: String, lat: String, callback: (RealtimeResponse) -> Unit)
```

**参数说明**:
- `lng`: 经度
- `lat`: 纬度
- `callback`: 回调函数，返回 `RealtimeResponse`

**使用示例**:
```kotlin
caiyunRepository.getRealtime("116.4074", "39.9042") { response ->
    if (response.status == "ok") {
        val temperature = response.result?.realtime?.temperature
        val skycon = response.result?.realtime?.skycon
        val aqi = response.result?.realtime?.airQuality?.aqi?.chn
        // 处理实时天气数据
    }
}
```

#### getDaily - 获取天气预报
```kotlin
fun getDaily(lng: String, lat: String, callback: (DailyResponse) -> Unit)
```

**参数说明**:
- `lng`: 经度
- `lat`: 纬度
- `callback`: 回调函数，返回 `DailyResponse`

**使用示例**:
```kotlin
caiyunRepository.getDaily("116.4074", "39.9042") { response ->
    if (response.status == "ok") {
        val daily = response.result?.daily
        val temperatures = daily?.temperature
        val skycons = daily?.skycon
        val lifeIndex = daily?.lifeIndex
        // 处理天气预报数据
    }
}
```

---

### 4.2 GaodeRepository

**文件路径**: `app/src/main/java/com/zoukx/hzweather01/network/respository/GaodeRepository.kt`

**职责**: 封装高德地图 API 的网络请求

**主要方法**:

#### getAddressByLocation - 逆地理编码
```kotlin
fun getAddressByLocation(lng: String, lat: String, callback: (GaodeResponse) -> Unit)
```

**参数说明**:
- `lng`: 经度
- `lat`: 纬度
- `callback`: 回调函数，返回 `GaodeResponse`

**使用示例**:
```kotlin
val gaodeRepository = GaodeRepository()
gaodeRepository.getAddressByLocation("116.4074", "39.9042") { response ->
    if (response.info == "OK") {
        val address = response.regeocode.address
        // 处理地址信息
    }
}
```

---

## 5. 配置说明

### 5.1 API 凭证配置

**文件**: `app/src/main/java/com/zoukx/hzweather01/common/MyApplication.kt`

```kotlin
class MyApplication : Application() {
    companion object {
        const val TOKEN_CAIYUN = "Q9emjVNcz28xYX2C"        // 彩云天气 Token
        const val TOKEN_GAODE = "5ecd80661913da37029b30ce71f5fc97"  // 高德地图 Key
        lateinit var context: Context
            private set
    }

    override fun onCreate() {
        super.onCreate()
        context = applicationContext
    }
}
```

**安全建议**:
- ⚠️ 生产环境中，建议将 API Key 存储在 `local.properties` 或环境变量中
- ⚠️ 不要将真实的 API Key 提交到公开的代码仓库
- ⚠️ 使用 ProGuard/R8 混淆保护 API Key

**推荐的安全配置方式**:

1. 在 `local.properties` 中配置:
```properties
CAIYUN_TOKEN=Q9emjVNcz28xYX2C
GAODE_KEY=5ecd80661913da37029b30ce71f5fc97
```

2. 在 `build.gradle.kts` 中读取:
```kotlin
android {
    defaultConfig {
        val properties = Properties()
        properties.load(project.rootProject.file("local.properties").inputStream())
        buildConfigField("String", "CAIYUN_TOKEN", "\"${properties.getProperty("CAIYUN_TOKEN")}\"")
        buildConfigField("String", "GAODE_KEY", "\"${properties.getProperty("GAODE_KEY")}\"")
    }
}
```

---

### 5.2 Retrofit 配置

**文件**: `app/src/main/java/com/zoukx/hzweather01/common/RetrofitManager.kt`

```kotlin
object RetrofitManager {
    
    // 基础 URL
    private const val BASE_URL_CAIYUN = "https://api.caiyunapp.com/"
    private const val BASE_URL_GAODE = "https://restapi.amap.com/"

    // Gson 配置
    private val gson = GsonBuilder()
        .setDateFormat("yyyy-MM-dd HH:mm:ss")
        .create()

    // Retrofit 实例
    private val retrofitCaiyun = Retrofit.Builder()
        .baseUrl(BASE_URL_CAIYUN)
        .addConverterFactory(GsonConverterFactory.create(gson))
        .build()

    private val retrofitGaode = Retrofit.Builder()
        .baseUrl(BASE_URL_GAODE)
        .addConverterFactory(GsonConverterFactory.create(gson))
        .build()

    // API 接口实例
    val caiyunApi: CaiyunApi by lazy {
        retrofitCaiyun.create(CaiyunApi::class.java)
    }

    val gaodeApi: GaodeApi by lazy {
        retrofitGaode.create(GaodeApi::class.java)
    }
}
```

**配置说明**:
- 使用单例模式管理 Retrofit 实例
- 支持延迟初始化 (lazy)
- 统一的 Gson 日期格式配置
- 分离不同服务的 Retrofit 实例

---

### 5.3 网络权限配置

**文件**: `app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
```

**权限说明**:
- `INTERNET`: 网络访问权限（必需）
- `ACCESS_FINE_LOCATION`: 精确位置权限（GPS）
- `ACCESS_COARSE_LOCATION`: 粗略位置权限（网络定位）
- `ACCESS_BACKGROUND_LOCATION`: 后台位置权限（Android 10+）

---

## 6. 错误处理

### 6.1 网络请求错误处理

所有 Repository 方法都实现了统一的错误处理机制：

```kotlin
fun searchPlaces(query: String, callback: (PlaceResponse) -> Unit) {
    val call = caiyunApi.searchPlaces(query, MyApplication.context.resources.getString(R.string.lan))
    call.enqueue(object : Callback<PlaceResponse> {
        override fun onResponse(call: Call<PlaceResponse?>, response: Response<PlaceResponse?>) {
            // 成功响应（包括 HTTP 错误码）
            callback(response.body() ?: PlaceResponse("ng", emptyList()))
        }

        override fun onFailure(call: Call<PlaceResponse?>, t: Throwable) {
            // 网络异常（无网络、超时等）
            Log.e(BaseActivity.ALL_TAG, "onFailure: ${t.message}", t)
            callback(PlaceResponse("ng", emptyList()))
        }
    })
}
```

**错误处理策略**:
1. **网络异常**: 返回默认失败响应（status = "ng"）
2. **空响应**: 使用 Elvis 操作符 (`?:`) 提供默认值
3. **日志记录**: 使用 `Log.e()` 记录错误信息
4. **回调保证**: 无论成功或失败，都会执行回调函数

---

### 6.2 常见错误码

#### 彩云天气 API

| 状态码 | 说明 | 处理方式 |
|-------|------|---------|
| ok | 请求成功 | 正常处理数据 |
| ng | 请求失败 | 检查参数、Token 是否正确 |

#### 高德地图 API

| info 值 | 说明 | 处理方式 |
|--------|------|---------|
| OK | 请求成功 | 正常处理数据 |
| INVALID_USER_KEY | Key 无效 | 检查 API Key 是否正确 |
| DAILY_QUERY_OVER_LIMIT | 访问超限 | 升级套餐或优化请求频率 |
| INVALID_PARAMS | 参数错误 | 检查经纬度格式 |

---

### 6.3 异常场景处理

**场景 1: 无网络连接**
```kotlin
// Repository 返回默认失败响应
callback(PlaceResponse("ng", emptyList()))

// ViewModel 层判断
if (response.status == "ok") {
    // 正常处理
} else {
    // 显示错误提示
    Toast.makeText(context, "网络请求失败", Toast.LENGTH_SHORT).show()
}
```

**场景 2: API 返回空数据**
```kotlin
// 使用安全调用和 Elvis 操作符
val temperature = response.result?.realtime?.temperature ?: 0.0f
val skycon = response.result?.realtime?.skycon ?: "CLEAR_DAY"
```

**场景 3: 数据解析失败**
```kotlin
// Gson 解析失败会抛出异常，被 onFailure 捕获
override fun onFailure(call: Call<PlaceResponse?>, t: Throwable) {
    Log.e(TAG, "解析失败: ${t.message}", t)
    callback(PlaceResponse("ng", emptyList()))
}
```

---

## 7. 最佳实践

### 7.1 异步请求管理

**使用 LiveData + ViewModel**:
```kotlin
class WeatherActivityViewModel : ViewModel() {
    
    private val caiyunRepository = CaiyunRepository()
    private var _location = MutableLiveData<Location>()
    
    val realtimeResult: LiveData<RealtimeResult> = _location.switchMap { location ->
        var result = MutableLiveData<RealtimeResult>()
        caiyunRepository.getRealtime(location.lng, location.lat) { realtimeResponse ->
            if (realtimeResponse.status == "ok") {
                result.postValue(realtimeResponse.result)
            }
        }
        result
    }
    
    fun changeLocation(lng: String, lat: String) {
        _location.postValue(Location(lng, lat))
    }
}
```

**优势**:
- 自动处理生命周期
- 避免内存泄漏
- 支持配置变更（屏幕旋转）
- 数据驱动 UI 更新

---

### 7.2 请求优化

**1. 避免重复请求**
```kotlin
// 使用 switchMap 自动取消上一个未完成的请求
val dailyResult: LiveData<DailyResult> = _location.switchMap { location ->
    // 当 location 改变时，之前的请求会被自动取消
    var result = MutableLiveData<DailyResult>()
    caiyunRepository.getDaily(location.lng, location.lat) { dailyResponse ->
        if (dailyResponse.status == "ok") {
            result.postValue(dailyResponse.result)
        }
    }
    result
}
```

**2. 缓存机制**
```kotlin
// 使用 SharedPreferences 缓存上次选择的位置
private fun saveLastLocation(lng: String, lat: String, placeName: String) {
    val sharedPreferences = getSharedPreferences("location_cache", Context.MODE_PRIVATE)
    sharedPreferences.edit().apply {
        putString("lng", lng)
        putString("lat", lat)
        putString("placeName", placeName)
        apply()
    }
}
```

**3. 请求防抖 (Debounce)**
```kotlin
// 搜索框输入防抖
private var searchJob: Job? = null

fun searchWithDebounce(query: String) {
    searchJob?.cancel()
    searchJob = viewModelScope.launch {
        delay(500) // 延迟 500ms
        caiyunRepository.searchPlaces(query) { response ->
            // 处理搜索结果
        }
    }
}
```

---

### 7.3 国际化支持

**语言配置**:
```kotlin
// values/strings.xml (英文)
<string name="lan">en_US</string>

// values-zh/strings.xml (中文)
<string name="lan">zh_CN</string>
```

**动态获取语言**:
```kotlin
val language = MyApplication.context.resources.getString(R.string.lan)
caiyunRepository.searchPlaces(query, language) { response ->
    // ...
}
```

---

### 7.4 测试建议

**单元测试示例**:
```kotlin
@Test
fun testSearchPlaces() {
    val repository = CaiyunRepository()
    val latch = CountDownLatch(1)
    
    repository.searchPlaces("北京") { response ->
        assertEquals("ok", response.status)
        assertTrue(response.places.isNotEmpty())
        latch.countDown()
    }
    
    latch.await(5, TimeUnit.SECONDS)
}
```

**Mock 测试**:
```kotlin
// 使用 MockWebServer 模拟 API 响应
val mockServer = MockWebServer()
mockServer.enqueue(MockResponse()
    .setResponseCode(200)
    .setBody("""{"status":"ok","places":[]}"""))
```

---

### 7.5 性能优化

**1. 图片资源优化**
- 天气图标使用 SVG 或 WebP 格式
- 背景图使用渐变色代替大图

**2. 网络请求优化**
- 使用 OkHttp 拦截器添加缓存策略
- 设置合理的超时时间
- 压缩请求/响应数据

**3. 内存优化**
- 及时取消未完成的网络请求
- 避免在 Activity/Fragment 中持有长生命周期对象
- 使用弱引用处理回调

---

## 附录

### A. 项目依赖

**build.gradle.kts (app)**:
```kotlin
dependencies {
    // Retrofit
    implementation("com.squareup.retrofit2:retrofit:2.9.0")
    implementation("com.squareup.retrofit2:converter-gson:2.9.0")
    
    // OkHttp
    implementation("com.squareup.okhttp3:okhttp:4.10.0")
    implementation("com.squareup.okhttp3:logging-interceptor:4.10.0")
    
    // Gson
    implementation("com.google.code.gson:gson:2.10.1")
    
    // Lifecycle & LiveData
    implementation("androidx.lifecycle:lifecycle-viewmodel-ktx:2.6.1")
    implementation("androidx.lifecycle:lifecycle-livedata-ktx:2.6.1")
    
    // Coroutines (可选)
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.1")
}
```

---

### B. 相关资源链接

- [彩云天气 API 文档](https://docs.caiyunapp.com/)
- [高德地图 Web 服务 API](https://lbs.amap.com/api/webservice/summary)
- [Retrofit 官方文档](https://square.github.io/retrofit/)
- [Gson 用户指南](https://github.com/google/gson/blob/master/UserGuide.md)
- [Android 官方 MVVM 架构指南](https://developer.android.com/jetpack/guide)

---

### C. 版本更新记录

| 版本 | 日期 | 更新内容 |
|-----|------|---------|
| 1.0 | 2026-02-05 | 初始版本，集成彩云天气和高德地图 API |

---

### D. 常见问题 FAQ

**Q1: 如何申请彩云天气 Token？**  
A: 访问 [彩云天气开放平台](https://dashboard.caiyunapp.com/)，注册账号后在控制台创建应用即可获得 Token。

**Q2: 高德地图 API 有请求限制吗？**  
A: 免费版有每日 30万次的请求限制，超出后需要付费或升级套餐。

**Q3: 为什么实时天气和预报使用不同的语言参数传递方式？**  
A: 这是彩云 API 的设计，实时天气接口不需要语言参数，预报接口需要 `lang` 参数控制返回语言。

**Q4: 如何切换到测试环境？**  
A: 修改 `RetrofitManager` 中的 `BASE_URL` 常量即可。

**Q5: 支持 IPv6 吗？**  
A: 彩云和高德的 API 服务器都支持 IPv6 访问。

---

## 许可声明

本文档基于 **HzWeather** 项目编写，仅供学习和开发参考使用。使用第三方 API 服务时，请遵守相应的服务条款和使用限制。

---

**文档版本**: v1.0  
**最后更新**: 2026年2月5日  
**维护者**: HzWeather 开发团队
