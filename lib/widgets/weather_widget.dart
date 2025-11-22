import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';

class WeatherWidget extends StatefulWidget {
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  @override
  void initState() {
    super.initState();
    // Fetch weather when widget initializes
    Future.microtask(
      () => Provider.of<WeatherProvider>(context, listen: false).fetchWeather(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final weather = weatherProvider.weather;

    if (weatherProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (weatherProvider.error != null) {
      return Card(
        margin: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Could not load weather: ${weatherProvider.error}'),
              ),
              TextButton(
                onPressed: () => weatherProvider.fetchWeather(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (weather == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Current Weather',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => weatherProvider.fetchWeather(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Image.network(
                  weatherProvider.getWeatherIconUrl(),
                  width: 50,
                  height: 50,
                  errorBuilder:
                      (context, error, stackTrace) =>
                          const Icon(Icons.cloud, size: 50),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      weather.description,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Feels like: ${weather.feelsLike.toStringAsFixed(1)}°C',
                    ),
                    Text('Humidity: ${weather.humidity}%'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
