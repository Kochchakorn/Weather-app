import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:homework4/model/weatherML.dart';
import 'package:http/http.dart' as http show get;

class WeatherServie {
  final String apiKey;

  WeatherServie(this.apiKey);

  Future<List> getCurrentLocation() async {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best);
    debugPrint(pos.toString());
    return [pos.latitude, pos.longitude];
  }

  Future<Weather> getWeather(List pos) async {
    final lat = pos[0];
    final lon = pos[1];
    final url =
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=th";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      return Weather.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Fail to load Weather data");
    }
  }

  Future<Weather> getWeatherByCity(String city, {String country = "TH"}) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city,$country&appid=$apiKey&units=metric&lang=th";
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      return Weather.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Fail to load Weather data");
    }
  }

  // ฟังก์ชันใหม่: ค้นหาสภาพอากาศด้วยรหัสไปรษณีย์
  Future<Weather> getWeatherByZipCode(String zipCode, {String country = "TH"}) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?zip=$zipCode,$country&appid=$apiKey&units=metric&lang=th";
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      return Weather.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Fail to load Weather data for zip code: $zipCode");
    }
  }
}