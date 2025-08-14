// Data model untuk menampung informasi cuaca dari API
class WeatherData {
  final double currentTemp;
  final String currentCondition;
  final String currentIcon;
  final int currentConditionId;
  final double currentFeelsLike;
  final int currentPressure;
  final int currentHumidity;
  final int currentClouds;
  final double currentUvi;
  final int currentVisibility;
  final double currentWindSpeed;
  final int currentSunrise;
  final int currentSunset;
  final String cityName;

  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  WeatherData({
    required this.currentTemp,
    required this.currentCondition,
    required this.currentIcon,
    required this.currentConditionId,
    required this.currentFeelsLike,
    required this.currentPressure,
    required this.currentHumidity,
    required this.currentClouds,
    required this.currentUvi,
    required this.currentVisibility,
    required this.currentWindSpeed,
    required this.currentSunrise,
    required this.currentSunset,
    required this.cityName,
    required this.hourly,
    required this.daily,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json, String cityName) {
    return WeatherData(
      currentTemp: (json['current']['temp'] as num).toDouble(),
      currentCondition: json['current']['weather'][0]['description'] as String,
      currentIcon: json['current']['weather'][0]['icon'] as String,
      currentConditionId: json['current']['weather'][0]['id'] as int,
      currentFeelsLike: (json['current']['feels_like'] as num).toDouble(),
      currentPressure: json['current']['pressure'] as int,
      currentHumidity: json['current']['humidity'] as int,
      currentClouds: json['current']['clouds'] as int,
      currentUvi: (json['current']['uvi'] as num).toDouble(),
      currentVisibility: (json['current']['visibility'] as num).toInt(),
      currentWindSpeed: (json['current']['wind_speed'] as num).toDouble(),
      currentSunrise: json['current']['sunrise'] as int,
      currentSunset: json['current']['sunset'] as int,
      cityName: cityName,
      hourly: (json['hourly'] as List<dynamic>?)
          ?.map((item) => HourlyWeather.fromJson(item as Map<String, dynamic>))
          .toList() ??
          [],
      daily: (json['daily'] as List<dynamic>?)
          ?.map((item) => DailyWeather.fromJson(item as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class HourlyWeather {
  final int dt;
  final double temp;
  final double feelsLike;
  final int weatherId;
  final String icon;

  HourlyWeather({
    required this.dt,
    required this.temp,
    required this.feelsLike,
    required this.weatherId,
    required this.icon,
  });

  factory HourlyWeather.fromJson(Map<String, dynamic> json) {
    return HourlyWeather(
      dt: json['dt'] as int,
      temp: (json['temp'] as num).toDouble(),
      feelsLike: (json['feels_like'] as num).toDouble(),
      weatherId: json['weather'][0]['id'] as int,
      icon: json['weather'][0]['icon'] as String,
    );
  }
}

class DailyWeather {
  final int dt;
  final double minTemp;
  final double maxTemp;
  final String condition;
  final int weatherId;
  final String summary;
  final String icon;

  DailyWeather({
    required this.dt,
    required this.minTemp,
    required this.maxTemp,
    required this.condition,
    required this.weatherId,
    required this.summary,
    required this.icon,
  });

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    return DailyWeather(
      dt: json['dt'] as int,
      minTemp: (json['temp']['min'] as num).toDouble(),
      maxTemp: (json['temp']['max'] as num).toDouble(),
      condition: json['weather'][0]['description'] as String,
      weatherId: json['weather'][0]['id'] as int,
      summary: json['summary'] as String? ?? 'Deskripsi tidak tersedia',
      icon: json['weather'][0]['icon'] as String,
    );
  }
}
