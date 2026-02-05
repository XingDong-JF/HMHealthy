package com.zoukx.hzweather01.common

import com.zoukx.hzweather01.R

data class Sky (val info: String, val icon: Int, val bg: Int)

private val sky = mapOf(
    "CLEAR_DAY" to Sky(MyApplication.context.resources.getString(R.string.CLEAR_DAY), R.drawable.ic_clear_day, R.drawable.bg_clear_day),
    "CLEAR_NIGHT" to Sky(MyApplication.context.resources.getString(R.string.CLEAR_NIGHT), R.drawable.ic_clear_night, R.drawable.bg_clear_night),
    "PARTLY_CLOUDY_DAY" to Sky(MyApplication.context.resources.getString(R.string.PARTLY_CLOUD_DAY), R.drawable.ic_partly_cloud_day, R.drawable.bg_partly_cloudy_day),
    "PARTLY_CLOUDY_NIGHT" to Sky(MyApplication.context.resources.getString(R.string.PARTLY_CLOUD_NIGHT), R.drawable.ic_partly_cloud_night, R.drawable.bg_partly_cloudy_night),
    "CLOUDY" to Sky(MyApplication.context.resources.getString(R.string.CLOUDY), R.drawable.ic_cloudy, R.drawable.bg_cloudy),
    "WIND" to Sky(MyApplication.context.resources.getString(R.string.WIND), R.drawable.ic_cloudy, R.drawable.bg_wind),
    "LIGHT_RAIN" to Sky(MyApplication.context.resources.getString(R.string.LIGHT_RAIN), R.drawable.ic_light_rain, R.drawable.bg_rain),
    "MODERATE_RAIN" to Sky(MyApplication.context.resources.getString(R.string.MODERATE_RAIN), R.drawable.ic_moderate_rain, R.drawable.bg_rain),
    "HEAVY_RAIN" to Sky(MyApplication.context.resources.getString(R.string.HEAVY_RAIN), R.drawable.ic_heavy_rain, R.drawable.bg_rain),
    "STORM_RAIN" to Sky(MyApplication.context.resources.getString(R.string.STORM_RAIN), R.drawable.ic_storm_rain, R.drawable.bg_rain),
    "THUNDER_SHOWER" to Sky(MyApplication.context.resources.getString(R.string.THUNDER_SHOWER), R.drawable.ic_thunder_shower, R.drawable.bg_rain),
    "SLEET" to Sky(MyApplication.context.resources.getString(R.string.SLEET), R.drawable.ic_sleet, R.drawable.bg_rain),
    "LIGHT_SNOW" to Sky(MyApplication.context.resources.getString(R.string.LIGHT_SNOW), R.drawable.ic_light_snow, R.drawable.bg_snow),
    "MODERATE_SNOW" to Sky(MyApplication.context.resources.getString(R.string.MODERATE_SNOW), R.drawable.ic_moderate_snow, R.drawable.bg_snow),
    "HEAVY_SNOW" to Sky(MyApplication.context.resources.getString(R.string.HEAVY_SNOW), R.drawable.ic_heavy_snow, R.drawable.bg_snow),
    "STORM_SNOW" to Sky(MyApplication.context.resources.getString(R.string.STORM_SNOW), R.drawable.ic_heavy_snow, R.drawable.bg_snow),
    "HAIL" to Sky(MyApplication.context.resources.getString(R.string.HAIL), R.drawable.ic_hail, R.drawable.bg_snow),
    "LIGHT_HAZE" to Sky(MyApplication.context.resources.getString(R.string.LIGHT_HAZE), R.drawable.ic_light_haze, R.drawable.bg_fog),
    "MODERATE_HAZE" to Sky(MyApplication.context.resources.getString(R.string.MODERATE_HAZE), R.drawable.ic_moderate_haze, R.drawable.bg_fog),
    "HEAVY_HAZE" to Sky(MyApplication.context.resources.getString(R.string.HEAVY_HAZE), R.drawable.ic_heavy_haze, R.drawable.bg_fog),
    "FOG" to Sky(MyApplication.context.resources.getString(R.string.FOG), R.drawable.ic_fog, R.drawable.bg_fog),
    "DUST" to Sky(MyApplication.context.resources.getString(R.string.DUST), R.drawable.ic_fog, R.drawable.bg_fog)
)

fun getSky(skycon: String): Sky {
    return sky[skycon] ?: sky["CLEAR_DAY"]!!
}
