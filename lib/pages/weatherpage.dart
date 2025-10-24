import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:homework4/model/weatherML.dart';
import 'package:homework4/service/weatherservice.dart';
import 'package:lottie/lottie.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _weatherService = WeatherServie("12ccb83192114efa2d11b552e015cb8a");
  Weather? _weather;
  
  String selectedCountry = "TH";
  String? selectedCity;
  String tempUnit = "C"; // C, F, K
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();
  
  static TextStyle textStyle = const TextStyle(
    fontFamily: 'IBM_Plex_Sans_Thai',
    fontSize: 20,
    color: Colors.amber,
  );

  // กำหนดประเทศและเมือง
  final Map<String, Map<String, dynamic>> countries = {
    "TH": {
      "name": "ประเทศไทย",
      "cities": ["Bangkok", "Phuket", "Chiang Mai", "Khon Kaen", "Kanchanaburi"]
    },
    "GB": {
      "name": "ประเทศอังกฤษ",
      "cities": ["London", "Manchester", "Birmingham", "Liverpool", "Edinburgh"]
    },
    "BR": {
      "name": "ประเทศบราซิล",
      "cities": ["São Paulo", "Rio de Janeiro", "Brasília", "Salvador", "Fortaleza"]
    },
    "FR": {
      "name": "ประเทศฝรั่งเศส",
      "cities": ["Paris", "Marseille", "Lyon", "Toulouse", "Nice"]
    },
    "KR": {
      "name": "ประเทศเกาหลีใต้",
      "cities": ["Seoul", "Busan", "Incheon", "Daegu", "Daejeon"]
    },
  };

  @override
  void initState() {
    super.initState();
    selectedCity = "Bangkok";
    selectedCountry = "TH";
    
    // เรียกแบบไม่ต้องปิด drawer
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchWeatherByCityInit();
    });
  }

  // ฟังก์ชันใหม่สำหรับ init
  _fetchWeatherByCityInit() async {
    if (selectedCity == null) return;
    
    try {
      final weather = await _weatherService.getWeatherByCity(
        selectedCity!,
        country: selectedCountry,
      );
      setState(() {
        _weather = weather;
      });
    } catch (e) {
      debugPrint("ERROR: ${e.toString()}");
      setState(() {
        _weather = null; // แสดง loading แทน
      });
      // แสดง error หลังจาก build เสร็จ
      Future.delayed(Duration(milliseconds: 500), () {
        _showErrorDialog("ไม่สามารถดึงข้อมูลสภาพอากาศได้: ${e.toString()}");
      });
    }
  }

  @override
  void dispose() {
    _zipCodeController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  // ดึงข้อมูลสภาพอากาศตามเมือง
  _fetchWeatherByCity() async {
    if (selectedCity == null) return;
    
    try {
      final weather = await _weatherService.getWeatherByCity(
        selectedCity!,
        country: selectedCountry,
      );
      setState(() {
        _weather = weather;
      });
      Navigator.pop(context); // ปิด drawer
    } catch (e) {
      debugPrint(e.toString());
      _showErrorDialog("ไม่สามารถดึงข้อมูลสภาพอากาศได้");
    }
  }

  // ดึงข้อมูลสภาพอากาศตามรหัสไปรษณีย์
  _fetchWeatherByZipCode() async {
    final zipCode = _zipCodeController.text.trim();
    if (zipCode.isEmpty) {
      _showErrorDialog("กรุณากรอกรหัสไปรษณีย์");
      return;
    }

    try {
      final weather = await _weatherService.getWeatherByZipCode(
        zipCode,
        country: selectedCountry,
      );
      setState(() {
        _weather = weather;
      });
      Navigator.pop(context); // ปิด drawer
    } catch (e) {
      debugPrint(e.toString());
      _showErrorDialog("ไม่พบข้อมูลสภาพอากาศสำหรับรหัสไปรษณีย์นี้");
    }
  }

  // ดึงข้อมูลสภาพอากาศตาม Latitude, Longitude
  _fetchWeatherByLatLon() async {
    final lat = _latController.text.trim();
    final lon = _lonController.text.trim();
    
    if (lat.isEmpty || lon.isEmpty) {
      _showErrorDialog("กรุณากรอก Latitude และ Longitude");
      return;
    }

    try {
      final latDouble = double.parse(lat);
      final lonDouble = double.parse(lon);
      final weather = await _weatherService.getWeather([latDouble, lonDouble]);
      setState(() {
        _weather = weather;
      });
      Navigator.pop(context); // ปิด drawer
    } catch (e) {
      debugPrint(e.toString());
      _showErrorDialog("ไม่สามารถดึงข้อมูลสภาพอากาศได้ กรุณาตรวจสอบ Latitude และ Longitude");
    }
  }
  // แสดง Error Dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("เกิดข้อผิดพลาด"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ตกลง"),
          ),
        ],
      ),
    );
  }

  // แปลงอุณหภูมิตามหน่วย
  String getTemperature() {
    if (_weather == null) return "--";
    double temp = _weather!.temperature;
    
    switch (tempUnit) {
      case "F":
        return "${((temp * 9/5) + 32).round()}";
      case "K":
        return "${(temp + 273.15).round()}";
      default: // C
        return "${temp.round()}";
    }
  }

  String getTempUnitSymbol() {
    switch (tempUnit) {
      case "F":
        return "°F";
      case "K":
        return "K";
      default:
        return "°C";
    }
  }

  // แสดง Dialog เลือกหน่วยอุณหภูมิ
  void _showTempUnitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("เลือกหน่วยอุณหภูมิ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("Celsius (°C)"),
              leading: Radio<String>(
                value: "C",
                groupValue: tempUnit,
                onChanged: (value) {
                  setState(() {
                    tempUnit = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text("Fahrenheit (°F)"),
              leading: Radio<String>(
                value: "F",
                groupValue: tempUnit,
                onChanged: (value) {
                  setState(() {
                    tempUnit = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text("Kelvin (K)"),
              leading: Radio<String>(
                value: "K",
                groupValue: tempUnit,
                onChanged: (value) {
                  setState(() {
                    tempUnit = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return "assets/lotties/Loading.json";
    switch (mainCondition.toLowerCase()) {
      case "clouds":
      case "fogs":
      case "mist":
      case "smoke":
      case "dust":
      case "haze":
        return "assets/lotties/cloud.json";
      case "rain":
      case "drizzle":
      case "shower rain":
        return "assets/lotties/Rain.json";
      case "thunderstorm":
        return "assets/lotties/thunder.json";
      default:
        return "assets/lotties/sunny.json";
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Colors.blue,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu, color: Colors.white, size: 40),
                    SizedBox(height: 10),
                    Text(
                      'เมนู',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              // เมนู 1: เลือกเมืองและประเทศ
              // เมนู 1: เลือกเมืองและประเทศ
              ExpansionTile(
                leading: Icon(Icons.location_city),
                title: Text("เลือกเมืองและประเทศ"),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("เลือกประเทศ:", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: countries.keys.map((countryCode) {
                            final isSelected = selectedCountry == countryCode;
                            return ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  selectedCountry = countryCode;
                                  // ⭐ ตรวจสอบว่า selectedCity ยังอยู่ในลิสต์ของประเทศใหม่หรือไม่
                                  final cities = countries[countryCode]!["cities"] as List<String>;
                                  if (!cities.contains(selectedCity)) {
                                    selectedCity = cities[0]; // ถ้าไม่มี ให้เลือกเมืองแรก
                                  }
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
                                foregroundColor: isSelected ? Colors.white : Colors.black,
                              ),
                              child: Text(
                                countries[countryCode]!["name"],
                                style: TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 16),
                        Text("เลือกเมือง:", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: selectedCity,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: (countries[selectedCountry]!["cities"] as List<String>)
                              .map((city) => DropdownMenuItem(value: city, child: Text(city)))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCity = value;
                            });
                          },
                        ),
                        SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _fetchWeatherByCity,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: Text("ค้นหา"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              // เมนู 2: ระบุรหัสไปรษณีย์
              // เมนู 2: ระบุรหัสไปรษณีย์
ExpansionTile(
  leading: Icon(Icons.markunread_mailbox),
  title: Text("ระบุรหัสไปรษณีย์"),
  children: [
    Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("เลือกประเทศ:", style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: countries.keys.map((countryCode) {
              final isSelected = selectedCountry == countryCode;
              return ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedCountry = countryCode;
                    selectedCity = null;          // <— สำคัญ!
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
                  foregroundColor: isSelected ? Colors.white : Colors.black,
                ),
                child: Text(
                  countries[countryCode]!["name"],
                  style: TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 16),
          Text("รหัสไปรษณีย์:", style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          TextField(
            controller: _zipCodeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "กรอกรหัสไปรษณีย์",
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _fetchWeatherByZipCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text("ค้นหา"),
            ),
          ),
        ],
      ),
    ),
  ],
),
              
              // เมนู 3: ระบุ Latitude, Longitude
              ExpansionTile(
                leading: Icon(Icons.my_location),
                title: Text("ระบุ Latitude & Longitude"),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Latitude:", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        TextField(
                          controller: _latController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: "เช่น 13.7563",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text("Longitude:", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        TextField(
                          controller: _lonController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: "เช่น 100.5018",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _fetchWeatherByLatLon,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: Text("ค้นหา"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            // ⭐ ส่วนพื้นหลัง - คุณสามารถใส่ Lottie animation ที่นี่
            Positioned.fill(
              child: Container(
                // TODO: ใส่ Lottie animation สำหรับพื้นหลังตรงนี้
                // ตัวอย่าง:
                color: Colors.white,
                // TODO: ใส่ Lottie animation สำหรับพื้นหลังตรงนี้
                // ตัวอย่าง:
                child: Lottie.asset(
                  "assets/lotties/star.json",
                  fit: BoxFit.cover,
                ), // สีพื้นหลังชั่วคราว
              ),
            ),
            
            // เนื้อหาหลัก
            Column(
              children: [
                // AppBar with menu icon
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          icon: Icon(Icons.menu, size: 30),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        ),
                      ),
                      Spacer(),
                    ],
                  ),
                ),
                
                Expanded(
                  child: Center(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        scrollbars: false, // ปิด scrollbar
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // โลโก้ Global
                            Lottie.asset(
                              "assets/lotties/global.json",
                              width: 150,
                              height: 150,
                            ),
                            
                            SizedBox(height: 20),
                            
                            // แสดงสภาพอากาศ
                            if (_weather != null) ...[
                              Lottie.asset(
                                getWeatherAnimation(_weather?.mainCondition),
                                width: 200,
                                height: 200,
                              ),
                              SizedBox(height: 16),
                              Text(
                                _weather?.cityName ?? "Loading City...",
                                style: textStyle.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),                             
                              // ปุ่มอุณหภูมิที่คลิกได้ + Hover Effect
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: _showTempUnitDialog,
                                  child: _TemperatureBox(
                                    temperature: getTemperature(),
                                    unit: getTempUnitSymbol(),
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: 16),
                              Text(
                                "${_weather?.stateCode ?? ""} ${_weather?.countryCode ?? ""}",
                                style: textStyle,
                              ),
                              SizedBox(height: 8),
                              
                              // แสดง Latitude & Longitude
                              Text(
                                "Lat: ${_weather?.latitude.toStringAsFixed(4) ?? "--"}, Lon: ${_weather?.longitude.toStringAsFixed(4) ?? "--"}",
                                style: textStyle.copyWith(fontSize: 14, color: Colors.grey),
                              ),
                              SizedBox(height: 8),
                              
                              Text(
                                _weather?.mainCondition ?? "",
                                style: textStyle.copyWith(
                                  fontSize: 24,
                                  color: Colors.blue,
                                ),
                              ),
                            ] else ...[
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text(
                                "กำลังโหลดข้อมูล...",
                                style: textStyle,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  }

// Widget แยกสำหรับ Temperature Box ที่มี Hover Effect
class _TemperatureBox extends StatefulWidget {
  final String temperature;
  final String unit;

  const _TemperatureBox({
    required this.temperature,
    required this.unit,
  });

  @override
  State<_TemperatureBox> createState() => _TemperatureBoxState();
}

class _TemperatureBoxState extends State<_TemperatureBox> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.yellow : Colors.transparent,
          border: Border.all(
            color: _isHovered ? Colors.yellow : Colors.white70,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          "${widget.temperature}${widget.unit}",
          style: TextStyle(
            fontFamily: 'IBM_Plex_Sans_Thai',
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: _isHovered ? Colors.white : Colors.redAccent,
          ),
        ),
      ),
    );
  }
}
