import '../core/api_client.dart';
import '../core/result.dart';
import '../models/weather.dart';

abstract class WeatherService {
  Future<Result<WeatherSnapshot>> getSnapshot(String county);
}

class MockWeatherService implements WeatherService {
  final ApiClient _client;
  MockWeatherService(this._client);

  @override
  Future<Result<WeatherSnapshot>> getSnapshot(String county) async {
    final res = await _client.get('/weather', query: {'county': county});
    return res.when(
      ok: (_) => Result.ok(_snapshotFor(county)),
      error: (m) => Result.error(m),
    );
  }

  WeatherSnapshot _snapshotFor(String county) {
    return WeatherSnapshot(
      county: county,
      currentTempC: 24,
      currentCondition: 'Partly cloudy',
      humidityPercent: 68,
      forecast: const [
        DailyForecast(dayLabel: 'Today', highC: 26, lowC: 16, rainChancePercent: 20, condition: 'cloudy'),
        DailyForecast(dayLabel: 'Tomorrow', highC: 24, lowC: 15, rainChancePercent: 65, condition: 'rain'),
        DailyForecast(dayLabel: 'Wed', highC: 23, lowC: 14, rainChancePercent: 80, condition: 'storm'),
        DailyForecast(dayLabel: 'Thu', highC: 25, lowC: 16, rainChancePercent: 30, condition: 'cloudy'),
        DailyForecast(dayLabel: 'Fri', highC: 27, lowC: 17, rainChancePercent: 10, condition: 'sunny'),
      ],
      alerts: const [
        WeatherAlert(
          title: 'Heavy rain expected Wednesday',
          message: 'Up to 40mm forecast. Delay fertilizer application until after the rain clears to avoid runoff loss.',
          level: WeatherAlertLevel.warning,
        ),
        WeatherAlert(
          title: 'Good planting window Friday to Sunday',
          message: 'Soil moisture and temperature are favorable for planting after midweek rain settles.',
          level: WeatherAlertLevel.info,
        ),
      ],
    );
  }
}
