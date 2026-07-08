enum WeatherAlertLevel { info, watch, warning }

class DailyForecast {
  final String dayLabel; // "Today", "Tue", "Wed"...
  final double highC;
  final double lowC;
  final int rainChancePercent;
  final String condition; // "sunny", "rain", "cloudy", "storm"

  const DailyForecast({
    required this.dayLabel,
    required this.highC,
    required this.lowC,
    required this.rainChancePercent,
    required this.condition,
  });
}

class WeatherAlert {
  final String title;
  final String message;
  final WeatherAlertLevel level;

  const WeatherAlert({required this.title, required this.message, required this.level});
}

class WeatherSnapshot {
  final String county;
  final double currentTempC;
  final String currentCondition;
  final int humidityPercent;
  final List<DailyForecast> forecast;
  final List<WeatherAlert> alerts;

  const WeatherSnapshot({
    required this.county,
    required this.currentTempC,
    required this.currentCondition,
    required this.humidityPercent,
    required this.forecast,
    required this.alerts,
  });
}
