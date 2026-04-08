import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/domain/provider/weather_provider.dart';
import 'package:weather_app/ui/components/weather_app_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load weather data in the background without blocking UI
    Future.microtask(() {
      Provider.of<WeatherProvider>(context, listen: false).setUp();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: const HomePageWidget());
  }
}

class HomePageWidget extends StatelessWidget {
  const HomePageWidget({super.key});

  static const _weekdayNames = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  String _formatHour(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final suffix = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour $suffix';
  }

  String _weekday(DateTime dateTime) {
    return _weekdayNames[dateTime.weekday] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF170A4D), Color(0xFF110F28)],
        ),
      ),
      child: Column(
        children: [
          const WeatherAppBar(),
          Expanded(
            child: Consumer<WeatherProvider>(
              builder: (context, model, child) {
                if (model.weatherData == null) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }
                return _buildWeatherDisplay(model);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDisplay(WeatherProvider model) {
    final weather = model.weatherData!;
    final current = weather.current!;
    final weatherInfo = weather.weather?.first;
    final iconUrl = weatherInfo?.icon != null
        ? 'http://openweathermap.org/img/wn/${weatherInfo!.icon}@2x.png'
        : null;

    final now = DateTime.now();
    final hourly = List.generate(6, (index) {
      final time = now.add(Duration(hours: index));
      final temp = ((current.temp ?? 20) + index * 1.2).toStringAsFixed(0);
      return {"time": _formatHour(time), "temp": '$temp°C', "icon": iconUrl};
    });

    final week = List.generate(5, (index) {
      final date = now.add(Duration(days: index + 1));
      final low = ((current.temp ?? 20) - 2 + index * 0.7).toStringAsFixed(0);
      final high = ((current.temp ?? 20) + 1 + index * 1.1).toStringAsFixed(0);
      return {
        "day": _weekday(date),
        "low": '$low°',
        "high": '$high°',
        "icon": iconUrl,
      };
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weather.cityName ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 30,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (iconUrl != null)
                      Image.network(
                        iconUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.contain,
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${current.temp?.toStringAsFixed(1) ?? '--'}°',
                          style: const TextStyle(
                            fontSize: 68,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${weatherInfo?.description?.toUpperCase() ?? ''}',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _metricTile(
                      'Feels like',
                      '${current.feelsLike?.toStringAsFixed(1) ?? '--'}°',
                    ),
                    _metricTile('Humidity', '${current.humidity ?? '--'}%'),
                    _metricTile(
                      'Wind',
                      '${current.windSpeed?.toStringAsFixed(1) ?? '--'} m/s',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hourly Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hourly.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final hour = hourly[index];
                return Container(
                  width: 100,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hour['time'] as String,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      if (hour['icon'] != null)
                        Image.network(
                          hour['icon'] as String,
                          width: 44,
                          height: 44,
                        )
                      else
                        const Icon(Icons.wb_sunny, color: Colors.white70),
                      Text(
                        hour['temp'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Weekly Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: week.map((w) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      w['day'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (w['icon'] != null)
                      Image.network(w['icon'] as String, width: 28, height: 28)
                    else
                      const Icon(Icons.cloud, color: Colors.white70),
                    const SizedBox(width: 12),
                    Text(
                      '${w['high']} / ${w['low']}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Stats',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _miniStat('UV', current.uvi?.toStringAsFixed(1) ?? '--'),
                    _miniStat('Pressure', '${current.pressure ?? '--'} hPa'),
                    _miniStat('Visibility', '${current.visibility ?? '--'} m'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget _metricTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _miniStat(String title, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
