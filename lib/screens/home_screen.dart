import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:weather_app_flutter/models/weather.dart';
import 'package:weather_app_flutter/services/weather_service.dart';
import 'global_weather_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Panggil layanan cuaca untuk API
  final WeatherService _weatherService = WeatherService();
  WeatherData? _weather;
  String _errorMessage = '';
  bool _showHourlyForecast = true;

  @override
  void initState() {
    super.initState();
    // Atur bahasa lokal untuk format tanggal
    initializeDateFormatting('id_ID', null).then((_) {
      _fetchWeather();
    });
  }

  // Fungsi untuk mengambil data cuaca
  void _fetchWeather() async {
    setState(() {
      _errorMessage = '';
      _weather = null;
    });
    try {
      Position position = await _weatherService.getCurrentLocation();
      final weather = await _weatherService.getWeatherByLocation(position);
      setState(() {
        _weather = weather;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _weather = null;
      });
    }
  }

  // Tampilkan emoji berdasarkan kode cuaca
  String _getWeatherEmoji(int weatherCode) {
    if (weatherCode >= 200 && weatherCode <= 232) {
      return '⛈️';
    } else if (weatherCode >= 300 && weatherCode <= 321) {
      return '🌧️';
    } else if (weatherCode >= 500 && weatherCode <= 531) {
      return '🌧️';
    } else if (weatherCode >= 600 && weatherCode <= 622) {
      return '🌨️';
    } else if (weatherCode >= 701 && weatherCode <= 781) {
      return '🌫️';
    } else if (weatherCode == 800) {
      return '☀️';
    } else if (weatherCode == 801) {
      return '🌤️';
    } else if (weatherCode == 802) {
      return '⛅';
    } else if (weatherCode >= 803 && weatherCode <= 804) {
      return '☁️';
    } else {
      return '🌡️';
    }
  }


  // Komponen pembantu untuk membuat kartu info
  Widget _buildInfoCard({
    required String title,
    required String icon,
    required Widget content,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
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
        child: Stack(
          children: [
            // Gambar latar belakang dengan opasitas
            Center(
              child: Opacity(
                opacity: 0.5,
                child: Image.asset(
                  'assets/background.png',
                  height: 300,
                  width: 300,
                ),
              ),
            ),
            // Konten utama aplikasi
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: _weather == null
                  ? Center(
                child: _errorMessage.isNotEmpty
                    ? Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red, fontSize: 18),
                  textAlign: TextAlign.center,
                )
                    : const CircularProgressIndicator(color: Colors.white),
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Cuaca saat ini
                  Column(
                    children: [
                      Text(_getWeatherEmoji(_weather!.currentConditionId), style: const TextStyle(fontSize: 64)),
                      const SizedBox(height: 8),
                      Text('${_weather!.currentTemp.round()}°C', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(_weather!.currentCondition.toUpperCase(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(_weather!.cityName, style: const TextStyle(fontSize: 20, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(DateFormat('EEEE, d MMMM y', 'id_ID').format(DateTime.now()), style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7))),
                    ],
                  ),
                  const SizedBox(height: 100),
                  // Bagian yang bisa digulir
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Bagian prakiraan per jam / per minggu
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _showHourlyForecast = true;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _showHourlyForecast ? Colors.white.withOpacity(0.2) : Colors.transparent,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: const Text('Per Jam', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _showHourlyForecast = false;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: !_showHourlyForecast ? Colors.white.withOpacity(0.2) : Colors.transparent,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: const Text('Per Minggu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Tampilkan prakiraan yang dipilih
                                _showHourlyForecast
                                    ? // Prakiraan Per Jam
                                SizedBox(
                                  height: 120,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _weather!.hourly.length > 24 ? 24 : _weather!.hourly.length,
                                    itemBuilder: (context, index) {
                                      final hourly = _weather!.hourly[index];
                                      return Container(
                                        width: 80,
                                        margin: const EdgeInsets.only(right: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(DateFormat.Hm().format(DateTime.fromMillisecondsSinceEpoch(hourly.dt * 1000)), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                            const SizedBox(height: 8),
                                            Text(_getWeatherEmoji(hourly.weatherId), style: const TextStyle(fontSize: 24)),
                                            const SizedBox(height: 8),
                                            Text('${hourly.temp.round()}°C', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                )
                                    : // Prakiraan Harian
                                SizedBox(
                                  height: 120,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _weather!.daily.length > 7 ? 7 : _weather!.daily.length,
                                    itemBuilder: (context, index) {
                                      final daily = _weather!.daily[index];
                                      return Container(
                                        width: 80,
                                        margin: const EdgeInsets.only(right: 12),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(DateFormat.E('id_ID').format(DateTime.fromMillisecondsSinceEpoch(daily.dt * 1000)), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                            const SizedBox(height: 8),
                                            Text(_getWeatherEmoji(daily.weatherId), style: const TextStyle(fontSize: 24)),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text('${daily.maxTemp.round()}°', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                                                const SizedBox(width: 4),
                                                Text('${daily.minTemp.round()}°', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7))),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Detail cuaca tambahan
                          _buildInfoCard(
                            title: 'KUALITAS UDARA',
                            icon: '🌬️',
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Memerlukan API terpisah',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Data ini tidak tersedia di OpenWeather One Call API 3.0.',
                                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                                ),
                              ],
                            ),
                            isFullWidth: true,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'INDEKS UV',
                                  icon: '☀️',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentUvi.round()}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                      Text('Sedang', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: _weather!.currentUvi / 11,
                                        backgroundColor: Colors.white.withOpacity(0.3),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.yellow),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'MATAHARI TERBIT',
                                  icon: '🌅',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(DateFormat.jm().format(DateTime.fromMillisecondsSinceEpoch(_weather!.currentSunrise * 1000)), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Terbenam: ${DateFormat.jm().format(DateTime.fromMillisecondsSinceEpoch(_weather!.currentSunset * 1000))}', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'ANGIN',
                                  icon: '�',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentWindSpeed.round()} m/s', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                      Text('Tenang', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'CURAH HUJAN',
                                  icon: '💧',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('0 mm', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                      Text('dalam 1 jam terakhir', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'TERASA SEPERTI',
                                  icon: '🌡️',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentFeelsLike.round()}°', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                      Text('Suhu yang dirasakan mirip dengan suhu sebenarnya.', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'KELEMBABAN',
                                  icon: '💧',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentHumidity}%', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                      Text('Titik embun saat ini adalah ${_weather!.currentFeelsLike.round()}°', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'VISIBILITAS',
                                  icon: '👁️',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentVisibility ~/ 1000} km', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                      Text('Jarak pandang sangat baik.', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'TEKANAN',
                                  icon: '⬇️',
                                  content: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_weather!.currentPressure} hPa', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                      Text('Tekanan normal.', style: TextStyle(color: Colors.white.withOpacity(0.7))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E40AF),
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.location_on_outlined, color: Colors.white),
              onPressed: _fetchWeather,
            ),
            IconButton(
              icon: const Icon(Icons.list_alt, color: Colors.white),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const GlobalWeatherScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: Container(),
    );
  }
}
