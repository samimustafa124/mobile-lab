import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http; // Using your http package

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Live Weather App',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
      ),
      home: const WeatherDashboard(),
    );
  }
}

// ---------------------------------------------------------------------------
// STATEFUL WIDGET: Manages live network requests & GPS state
// ---------------------------------------------------------------------------
class WeatherDashboard extends StatefulWidget {
  const WeatherDashboard({super.key});

  @override
  State<WeatherDashboard> createState() => _WeatherDashboardState();
}

class _WeatherDashboardState extends State<WeatherDashboard> {
  String currentCity = "Enter a city or use GPS";
  String temperature = "--°C";
  String condition = "Unknown";
  bool isLoading = false;

  // We use open-meteo.com because it's a free, live public API that doesn't require API keys
  Future<void> fetchLiveWeatherByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final currentWeather = data['current_weather'];
        final double tempC = currentWeather['temperature'];
        final int weatherCode = currentWeather['weathercode'];

        setState(() {
          isLoading = false;
          currentCity = "GPS Location";
          temperature = "${tempC.toStringAsFixed(1)}°C";
          condition = _parseWeatherCode(weatherCode);
        });
      } else {
        throw 'Failed to load weather data from server.';
      }
    } catch (e) {
      throw 'Network error: Unable to contact weather service.';
    }
  }

  // GPS Workflow
  Future<void> getGPSLocationAndWeather() async {
    setState(() {
      isLoading = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled on your device.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Location permissions were denied.';
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Permissions are permanently denied. Please fix in device settings.';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );

      // Fetch actual data using coordinates
      await fetchLiveWeatherByCoordinates(position.latitude, position.longitude);

    } catch (error) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.redAccent),
      );
    }
  }

  // Maps international weather code indices to clean strings
  String _parseWeatherCode(int code) {
    if (code == 0) return 'Sunny';
    if (code <= 3) return 'Cloudy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    return 'Stormy';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Weather'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: getGPSLocationAndWeather,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.my_location),
              label: const Text('Fetch Live Local Weather via GPS'),
            ),
            const SizedBox(height: 40),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : WeatherDisplayCard(
                    city: currentCity,
                    temp: temperature,
                    condition: condition,
                  ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// STATELESS WIDGET: Totally decoupled UI presentation layer
// ---------------------------------------------------------------------------
class WeatherDisplayCard extends StatelessWidget {
  final String city;
  final String temp;
  final String condition;

  const WeatherDisplayCard({
    super.key,
    required this.city,
    required this.temp,
    required this.condition,
  });

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'rainy':
        return Icons.umbrella;
      case 'cloudy':
        return Icons.cloud;
      case 'snowy':
        return Icons.ac_unit;
      case 'stormy':
        return Icons.thunderstorm;
      default:
        return Icons.wb_sunny;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Text(city, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Icon(_getWeatherIcon(condition), size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            Text(temp, style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w200)),
            const SizedBox(height: 8),
            Text(condition, style: const TextStyle(fontSize: 22, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}