import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  late Future<Weather> weatherFuture;

  @override
  void initState() {
    super.initState();
    // Default to Manila
    weatherFuture = WeatherService.getWeather('Manila');
  }

  void _searchWeather() {
    if (_cityController.text.trim().isEmpty) return;
    setState(() {
      weatherFuture = WeatherService.getWeather(_cityController.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The background gradient makes it look like a real weather app
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade300, Colors.blue.shade900],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Search Bar ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _cityController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search City...",
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: _searchWeather,
                    ),
                  ),
                  onSubmitted: (_) => _searchWeather(),
                ),
              ),

              // --- Weather Info ---
              Expanded(
                child: FutureBuilder<Weather>(
                  future: weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text("City not found",
                            style: TextStyle(color: Colors.white)),
                      );
                    }

                    final data = snapshot.data!;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          data.city.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Icon(Icons.cloud, size: 100, color: Colors.white),
                        const SizedBox(height: 10),
                        Text(
                          "${data.temperature.toStringAsFixed(1)}°C",
                          style: const TextStyle(
                              fontSize: 80, fontWeight: FontWeight.w200, color: Colors.white
                          ),
                        ),
                        Text(
                          data.description.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white70, letterSpacing: 1.5
                          ),
                        ),
                        const SizedBox(height: 40),

                        // --- Bottom Stats ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatCard("Humidity", "${data.humidity}%", Icons.water_drop),
                            _buildStatCard("Wind", "${data.windSpeed}m/s", Icons.air),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}