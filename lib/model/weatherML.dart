// ignore: file_names
class Weather {
  final String cityName;
  final double temperature;
  final String mainCondition;
  final String stateCode;
  final String countryCode;
  final double latitude;
  final double longitude;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.mainCondition,
    required this.stateCode,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
  });

  factory Weather.fromJson(Map<String, dynamic> json){
    return Weather(
      cityName: json["name"],
      temperature: json["main"]["temp"].toDouble(),
      mainCondition: json["weather"][0]["main"],
      stateCode: json["sys"].containsKey("state") ? json["sys"]["state"] : "",
      countryCode: json["sys"]["country"],
      latitude: json["coord"]["lat"].toDouble(),
      longitude: json["coord"]["lon"].toDouble(),
    );
  }
}