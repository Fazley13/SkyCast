
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() => runApp(const SkyCastApp());

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SkyCast',
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF101B35),
        useMaterial3: true,
      ),
      home: const WeatherHome(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  Map<String, dynamic>? weather;
  String city = 'Dhaka';
  bool loading = true;
  String? error;
  final searchController = TextEditingController();

  static const bg = Color(0xFF101B35);
  static const accent = Color(0xFF8BC5FF);

@override
void initState() {
  super.initState();
  _loadInitialWeather();
}


Future<void> _loadInitialWeather() async {
  try {
    bool serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      await fetchWeather(23.8103, 90.4125, 'Dhaka');
      return;
    }

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await fetchWeather(23.8103, 90.4125, 'Dhaka');
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 12),
      ),
    );

    await fetchWeather(
      position.latitude,
      position.longitude,
      'Current Location',
    );
  } catch (e) {
    await fetchWeather(23.8103, 90.4125, 'Dhaka');
  }
}


  Future<void> fetchWeather(double lat, double lon, String name) async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$lat',
        'longitude': '$lon',
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m,uv_index',
        'hourly':
            'temperature_2m,precipitation_probability,weather_code',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,uv_index_max,sunrise,sunset',
        'timezone': 'auto',
        'forecast_days': '7',
      });

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('Weather service unavailable');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        weather = data;
        city = name;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Could not load weather. Check your internet connection.';
      });
    }
  }

  Future<void> searchCity() async {
    final query = searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final uri = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {'name': query, 'count': '1', 'language': 'en', 'format': 'json'},
      );

      final response = await http.get(uri);
      final data = jsonDecode(response.body);
      final results = data['results'];

      if (results == null || results.isEmpty) {
        throw Exception('City not found');
      }

      final place = results[0];
      await fetchWeather(
        (place['latitude'] as num).toDouble(),
        (place['longitude'] as num).toDouble(),
        place['name'].toString(),
      );
      searchController.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'City not found. Try another city name.';
      });
    }
  }

  String condition(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  IconData weatherIcon(int code, {bool night = false}) {
    if (code == 0) {
      return night ? Icons.nightlight_round : Icons.wb_sunny_rounded;
    }
    if (code <= 3) return Icons.cloud_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 67) return Icons.grain_rounded;
    if (code <= 77) return Icons.ac_unit_rounded;
    if (code <= 82) return Icons.water_drop_rounded;
    return Icons.thunderstorm_rounded;
  }

  Widget panel({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: child,
    );
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 19, fontWeight: FontWeight.bold)),
          if (subtitle != null)
            Text(subtitle,
                style: const TextStyle(color: accent, fontSize: 12)),
        ],
      ),
    );
  }


Widget metric(String title, String value, IconData icon) {
  return panel(
    padding: const EdgeInsets.all(13),
    child: Row(
      children: [
        Icon(icon, color: accent, size: 25),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: .65),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF172C50), bg, Color(0xFF10182D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: accent))
              : error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.cloud_off,
                                size: 65, color: accent),
                            const SizedBox(height: 18),
                            Text(error!, textAlign: TextAlign.center),
                            const SizedBox(height: 18),
                            ElevatedButton(
                              onPressed: () =>
                                  fetchWeather(23.8103, 90.4125, 'Dhaka'),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _buildWeather(),
        ),
      ),
    );
  }

  Widget _buildWeather() {
    final current = weather!['current'];
    final hourly = weather!['hourly'];
    final daily = weather!['daily'];

    final temp = (current['temperature_2m'] as num).round();
    final feels = (current['apparent_temperature'] as num).round();
    final code = current['weather_code'] as int;
    final night = current['is_day'] == 0;

    return RefreshIndicator(
      color: accent,
      onRefresh: () {
        final geo = weather!['latitude'] as num;
        final lon = weather!['longitude'] as num;
        return fetchWeather(geo.toDouble(), lon.toDouble(), city);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
        children: [
          Row(
  children: [
    const Spacer(),
              IconButton(
  tooltip: 'Use my current location',
  onPressed: _loadInitialWeather,
  icon: const Icon(Icons.my_location_rounded, color: accent),
),
              IconButton(
                onPressed: () => fetchWeather(
                  (weather!['latitude'] as num).toDouble(),
                  (weather!['longitude'] as num).toDouble(),
                  city,
                ),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => searchCity(),
            decoration: InputDecoration(
              hintText: 'Search city...',
              prefixIcon: const Icon(Icons.search, color: accent),
              suffixIcon: IconButton(
                onPressed: searchCity,
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: .08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(city,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 25, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(
            DateFormat('EEEE, d MMMM').format(DateTime.now()),
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: .6)),
          ),
          const SizedBox(height: 22),
          Icon(weatherIcon(code, night: night),
              size: 100, color: const Color(0xFFFFD479)),
          const SizedBox(height: 5),
          Text('$temp°',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 76, fontWeight: FontWeight.w300, height: 1.1)),
          Text(condition(code),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, color: accent)),
          const SizedBox(height: 8),
          Text('Feels like $feels°',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: .65))),
          const SizedBox(height: 30),

          sectionTitle('Today at a glance'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.65,
            children: [
              metric('Humidity', '${current['relative_humidity_2m']}%',
                  Icons.water_drop_outlined),
              metric('Wind Speed', '${current['wind_speed_10m']} km/h',
                  Icons.air_rounded),
              metric('UV Index', '${current['uv_index']}',
                  Icons.wb_sunny_outlined),
              metric('Precipitation', '${current['precipitation']} mm',
                  Icons.grain_rounded),
            ],
          ),
          const SizedBox(height: 28),

          sectionTitle('Hourly Forecast', subtitle: 'Next 24 hours'),
          panel(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: SizedBox(
              height: 112,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 24,
                itemBuilder: (context, index) {
                  final time = DateTime.parse(hourly['time'][index]);
                  final hCode = hourly['weather_code'][index] as int;
                  return SizedBox(
                    width: 67,
                    child: Column(
                      children: [
                        Text(index == 0
                            ? 'Now'
                            : DateFormat('ha').format(time)),
                        const SizedBox(height: 12),
                        Icon(weatherIcon(hCode), color: accent, size: 25),
                        const SizedBox(height: 10),
                        Text(
                            '${(hourly['temperature_2m'][index] as num).round()}°',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        Text('${hourly['precipitation_probability'][index]}%',
                            style: const TextStyle(
                                color: accent, fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 28),

          sectionTitle('7-Day Forecast', subtitle: 'Next 7 days'),
          panel(
            child: Column(
              children: List.generate(7, (index) {
                final date = DateTime.parse(daily['time'][index]);
                final dCode = daily['weather_code'][index] as int;
                final max =
                    (daily['temperature_2m_max'][index] as num).round();
                final min =
                    (daily['temperature_2m_min'][index] as num).round();

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 65,
                        child: Text(
                          index == 0
                              ? 'Today'
                              : DateFormat('EEE').format(date),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Icon(weatherIcon(dCode), color: accent, size: 23),
                      const Spacer(),
                      Text('$max°',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 20),
                      SizedBox(
                        width: 35,
                        child: Text('$min°',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: .55))),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 25),
          Center(
            child: Text(
              'Weather data powered by Open-Meteo',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: .4), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
