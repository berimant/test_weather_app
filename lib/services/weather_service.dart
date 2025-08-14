import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/weather.dart';

class WeatherService {
  final String _apiKey = "31467a0d677f81d10a2b7424bfb9d0a1";
  final String _oneCallBaseUrl = "https://api.openweathermap.org/data/3.0/onecall";
  final String _geoUrl = "http://api.openweathermap.org/geo/1.0/direct";
  final String _reverseGeoUrl = "http://api.openweathermap.org/geo/1.0/reverse";

  // Ambil cuaca berdasarkan nama kota
  Future<WeatherData> getWeatherByCityName(String cityName) async {
    // 1. Dapatkan koordinat dari nama kota
    final geoResponse = await http.get(Uri.parse('$_geoUrl?q=$cityName&limit=1&appid=$_apiKey'));
    if (geoResponse.statusCode != 200) {
      throw Exception('Gagal menemukan lokasi untuk $cityName');
    }
    final geoJson = jsonDecode(geoResponse.body);
    if (geoJson.isEmpty) {
      throw Exception('Kota tidak ditemukan');
    }
    final lat = geoJson[0]['lat'];
    final lon = geoJson[0]['lon'];

    // 2. Gunakan koordinat untuk mengambil data cuaca
    final weatherResponse = await http.get(Uri.parse('$_oneCallBaseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&exclude=minutely,alerts'));
    if (weatherResponse.statusCode != 200) {
      throw Exception('Gagal memuat data cuaca');
    }
    final weatherJson = jsonDecode(weatherResponse.body);

    return WeatherData.fromJson(weatherJson, cityName);
  }

  // Ambil cuaca berdasarkan lokasi perangkat saat ini
  Future<WeatherData> getWeatherByLocation(Position position) async {
    // 1. Dapatkan nama kota dari koordinat
    final cityName = await _getCityNameFromCoordinates(position.latitude, position.longitude);

    // 2. Ambil data cuaca dengan koordinat
    final weatherResponse = await http.get(Uri.parse('$_oneCallBaseUrl?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric&exclude=minutely,alerts'));
    if (weatherResponse.statusCode != 200) {
      throw Exception('Gagal memuat data cuaca');
    }
    final weatherJson = jsonDecode(weatherResponse.body);

    return WeatherData.fromJson(weatherJson, cityName);
  }

  // Helper untuk mendapatkan nama kota
  Future<String> _getCityNameFromCoordinates(double lat, double lon) async {
    final response = await http.get(Uri.parse('$_reverseGeoUrl?lat=$lat&lon=$lon&limit=1&appid=$_apiKey'));
    if (response.statusCode != 200) {
      throw Exception('Gagal mendapatkan nama kota dari lokasi');
    }
    final json = jsonDecode(response.body);
    if (json.isEmpty) {
      return 'Lokasi Tidak Dikenal';
    }
    return json[0]['name'] as String;
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Layanan lokasi dinonaktifkan.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Izin lokasi ditolak.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Izin lokasi ditolak permanen, tidak dapat meminta izin.');
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }
}
