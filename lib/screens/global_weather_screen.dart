import 'package:flutter/material.dart';
import 'package:weather_app_flutter/models/weather.dart';
import 'package:weather_app_flutter/services/weather_service.dart';

class GlobalWeatherScreen extends StatefulWidget {
  const GlobalWeatherScreen({super.key});

  @override
  State<GlobalWeatherScreen> createState() => _GlobalWeatherScreenState();
}

class _GlobalWeatherScreenState extends State<GlobalWeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _searchController = TextEditingController();

  final List<String> _hardcodedCities = [
    'Tokyo',
    'New York',
    'London',
    'Makassar',
    'Jakarta',
    'Singapore',
  ];

  List<WeatherData> _cityWeatherList = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchInitialWeather();
  }

  // Mengambil cuaca untuk kota-kota awal
  Future<void> _fetchInitialWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final List<Future<WeatherData>> futures = _hardcodedCities
          .map((city) => _weatherService.getWeatherByCityName(city))
          .toList();
      final results = await Future.wait(futures);
      setState(() {
        _cityWeatherList = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Mencari dan menambahkan kota baru
  Future<void> _searchAndAddCity(String cityName) async {
    final trimmedCityName = cityName.trim();
    if (trimmedCityName.isEmpty) {
      setState(() {
        _errorMessage = 'Nama kota tidak boleh kosong.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final newWeather = await _weatherService.getWeatherByCityName(trimmedCityName);
      setState(() {
        _cityWeatherList.insert(0, newWeather);
        _isLoading = false;
        _searchController.clear();
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Tidak dapat menemukan kota '$trimmedCityName'";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Cuaca Global', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4C1D95),
              Color(0xFF1E40AF),
              Color(0xFF312E81),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: _searchAndAddCity,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Cari Kota',
                      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () => _searchAndAddCity(_searchController.text),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white, width: 2.0),
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                  ),
                ),
                if (_isLoading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator(color: Colors.white)),
                  )
                else if (_errorMessage.isNotEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: _cityWeatherList.length,
                      itemBuilder: (context, index) {
                        final weather = _cityWeatherList[index];
                        final iconCode = weather.hourly.isNotEmpty ? weather.hourly[0].icon : '01d';
                        return _buildWeatherCard(weather, iconCode);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard(WeatherData weather, String iconCode) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.network(
                'https://openweathermap.org/img/wn/$iconCode@2x.png',
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.cityName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    weather.currentCondition,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            '${weather.currentTemp.toStringAsFixed(0)}°C',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
