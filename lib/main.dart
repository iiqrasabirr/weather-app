import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Real Weather App',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController = TextEditingController();
  final String apiKey = "e4e5610d77c55502d3a765ec9cde4259";

  Map<String, dynamic>? weather;
  Map<String, dynamic>? forecast;
  bool isLoading = false;
  String errorMessage = "";
  bool isSearching = false;

  // Murree & Galyat Specific Areas
  final List<String> murreeAreas = [
    "Murree",
    "Bhurban",
    "Patriata",
    "Jhika Gali",
    "Ghora Gali",
    "Nathiagali",
    "Changla Gali",
    "Ayubia",
    "Dungagali",
    "Upper Topa",
    "Lower Topa",
    "Kuldana",
  ];

  // Islamabad Sectors & Areas
  final List<String> islamabadAreas = [
    "Islamabad",
    "Blue Area Islamabad",
    "F-6 Islamabad",
    "F-7 Islamabad",
    "F-8 Islamabad",
    "G-9 Islamabad",
    "I-8 Islamabad",
    "Gulberg Greens Islamabad",
    "Bahria Town Islamabad",
    "DHA Islamabad",
    "Daman-e-Koh",
    "Pir Sohawa",
  ];

  // Lahore Sectors & Areas
  final List<String> lahoreAreas = [
    "Lahore",
    "Gulberg Lahore",
    "DHA Lahore",
    "Johar Town Lahore",
    "Model Town Lahore",
    "Mall Road Lahore",
    "Bahria Town Lahore",
  ];

  // Karachi Sectors & Areas
  final List<String> karachiAreas = [
    "Karachi",
    "Clifton Karachi",
    "Defence Karachi",
    "Gulshan-e-Iqbal Karachi",
    "North Nazimabad Karachi",
    "Saddar Karachi",
  ];

  // Northern Areas & Hill Stations
  final List<String> hillStations = [
    "Skardu",
    "Hunza",
    "Gilgit",
    "Naran",
    "Kaghan",
    "Kalam",
    "Swat",
    "Malam Jabba",
    "Babusar",
    "Fairy Meadows",
    "Shogran",
    "Chitral",
  ];

  // Major Pakistan Cities
  final List<String> pakistaniCities = [
    "Rawalpindi",
    "Peshawar",
    "Quetta",
    "Multan",
    "Faisalabad",
    "Sialkot",
    "Gujranwala",
    "Abbottabad",
    "Muzaffarabad",
    "Mirpur",
    "Mardan",
    "Sukkur",
    "Bahawalpur",
    "Sargodha",
    "Rahim Yar Khan",
    "Larkana",
    "Gujrat",
    "Sheikhupura",
    "Jhelum",
    "Attock",
    "Dera Ismail Khan",
    "Sahiwal",
    "Wah Cantt",
  ];

  // Popular International Cities
  final List<String> worldCities = [
    "London",
    "New York",
    "Dubai",
    "Makkah",
    "Madinah",
    "Riyadh",
    "Istanbul",
    "Toronto",
    "Tokyo",
  ];

  @override
  void initState() {
    super.initState();
    fetchCurrentLocationWeather();
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  /// Fetch weather using GPS Device Location
  Future<void> fetchCurrentLocationWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Fallback to default city if GPS disabled
        await getWeatherByCity("Islamabad");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await getWeatherByCity("Islamabad");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await getWeatherByCity("Islamabad");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );

      await getWeatherByCoordinates(position.latitude, position.longitude);
    } catch (e) {
      await getWeatherByCity("Islamabad");
    }
  }

  /// Fetch weather by Latitude and Longitude
  Future<void> getWeatherByCoordinates(double lat, double lon) async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    final weatherUrl = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric",
    );
    final forecastUrl = Uri.parse(
      "https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric",
    );

    try {
      final resWeather = await http.get(weatherUrl);
      final resForecast = await http.get(forecastUrl);

      if (resWeather.statusCode == 200) {
        setState(() {
          weather = jsonDecode(resWeather.body);
          forecast = resForecast.statusCode == 200
              ? jsonDecode(resForecast.body)
              : null;
          isLoading = false;
          if (weather != null && weather!['name'] != null) {
            cityController.text = weather!['name'];
          }
        });
      } else {
        setState(() {
          errorMessage = "Unable to fetch location weather.";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Check your internet connection.";
        isLoading = false;
      });
    }
  }

  /// Fetch weather by City Name
  Future<void> getWeatherByCity(String city) async {
    final queryCity = city.trim();
    if (queryCity.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = "";
      isSearching = false;
    });

    final weatherUrl = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=${Uri.encodeComponent(queryCity)}&appid=$apiKey&units=metric",
    );
    final forecastUrl = Uri.parse(
      "https://api.openweathermap.org/data/2.5/forecast?q=${Uri.encodeComponent(queryCity)}&appid=$apiKey&units=metric",
    );

    try {
      final resWeather = await http.get(weatherUrl);
      final resForecast = await http.get(forecastUrl);

      if (resWeather.statusCode == 200) {
        setState(() {
          weather = jsonDecode(resWeather.body);
          forecast = resForecast.statusCode == 200
              ? jsonDecode(resForecast.body)
              : null;
          isLoading = false;
          cityController.text = weather!['name'] ?? queryCity;
        });
      } else {
        final data = jsonDecode(resWeather.body);
        final msg = data['message'] != null
            ? data['message'].toString()
            : "City not found!";
        setState(() {
          errorMessage = msg[0].toUpperCase() + msg.substring(1);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Check your internet connection.";
        isLoading = false;
      });
    }
  }

  void openCitySelectorSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white38,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Select Location / City",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ListTile(
                    leading: const Icon(Icons.my_location, color: Colors.cyanAccent),
                    title: const Text(
                      "Use Current GPS Location",
                      style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      fetchCurrentLocationWeather();
                    },
                  ),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),

                  // Murree & Galyat
                  const Text(
                    "🌲 Murree & Galyat Areas",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: murreeAreas.map((area) {
                      return ActionChip(
                        label: Text(
                          area,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(area);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Islamabad
                  const Text(
                    "🏛️ Islamabad Areas & Sectors",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: islamabadAreas.map((area) {
                      return ActionChip(
                        label: Text(
                          area,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(area);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Lahore
                  const Text(
                    "🏰 Lahore Sectors & Areas",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: lahoreAreas.map((area) {
                      return ActionChip(
                        label: Text(
                          area,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(area);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Karachi
                  const Text(
                    "🌊 Karachi Sectors & Areas",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: karachiAreas.map((area) {
                      return ActionChip(
                        label: Text(
                          area,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(area);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Northern Areas
                  const Text(
                    "🏔️ Northern Areas & Hill Stations",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: hillStations.map((place) {
                      return ActionChip(
                        label: Text(
                          place,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(place);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Pakistan Cities
                  const Text(
                    "🇵🇰 Other Pakistan Cities",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: pakistaniCities.map((city) {
                      return ActionChip(
                        label: Text(
                          city,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(city);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // World Cities
                  const Text(
                    "🌍 Global World Cities",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: worldCities.map((city) {
                      return ActionChip(
                        label: Text(
                          city,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: () {
                          Navigator.pop(context);
                          getWeatherByCity(city);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String? iconCode;
    if (weather != null &&
        weather!['weather'] != null &&
        (weather!['weather'] as List).isNotEmpty) {
      iconCode = weather!['weather'][0]['icon'];
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(now);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Header Bar with App Logo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Weather App Logo Badge
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.orangeAccent, Colors.amber],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66FFC107),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.wb_sunny_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Location / City Name
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              weather != null
                                  ? "${weather!['name']}${weather!['sys']?['country'] != null ? ', ${weather!['sys']['country']}' : ''}"
                                  : "Weather App",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.my_location, color: Colors.cyanAccent),
                      tooltip: "Current GPS Location",
                      onPressed: fetchCurrentLocationWeather,
                    ),
                    IconButton(
                      icon: Icon(
                        isSearching ? Icons.close : Icons.search,
                        color: Colors.white,
                      ),
                      tooltip: "Search City",
                      onPressed: () {
                        setState(() {
                          isSearching = !isSearching;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.location_city, color: Colors.white),
                      tooltip: "Select City List",
                      onPressed: openCitySelectorSheet,
                    ),
                  ],
                ),
              ),

              // Search Bar Field (Toggled or Always Searchable)
              if (isSearching)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: TextField(
                    controller: cityController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: "Type city (e.g. Lahore, Islamabad, London)...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward, color: Colors.white),
                        onPressed: () {
                          getWeatherByCity(cityController.text);
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white12,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (val) => getWeatherByCity(val),
                  ),
                ),

              // Quick Access City Chips Horizontal Bar
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.my_location, size: 16, color: Colors.cyanAccent),
                        label: const Text("My Location", style: TextStyle(color: Colors.cyanAccent)),
                        backgroundColor: Colors.white12,
                        side: BorderSide.none,
                        onPressed: fetchCurrentLocationWeather,
                      ),
                    ),
                    ...pakistaniCities.take(8).map((city) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(city, style: const TextStyle(color: Colors.white)),
                          backgroundColor: Colors.white12,
                          side: BorderSide.none,
                          onPressed: () => getWeatherByCity(city),
                        ),
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.more_horiz, size: 18, color: Colors.white),
                        label: const Text("All Cities", style: TextStyle(color: Colors.white)),
                        backgroundColor: Colors.white24,
                        side: BorderSide.none,
                        onPressed: openCitySelectorSheet,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Body Content
              Expanded(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: const Color(0xFF203A43),
                  onRefresh: fetchCurrentLocationWeather,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        if (isLoading) ...[
                          const SizedBox(height: 80),
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 20),
                          const Text(
                            "Fetching Weather Data...",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ] else if (errorMessage.isNotEmpty) ...[
                          const SizedBox(height: 60),
                          const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
                          const SizedBox(height: 15),
                          Text(
                            errorMessage,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: openCitySelectorSheet,
                            icon: const Icon(Icons.search),
                            label: const Text("Select City"),
                          ),
                        ] else if (weather != null) ...[
                          // Main Weather Overview Card
                          const SizedBox(height: 10),
                          Text(
                            formattedDate,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 10),

                          if (iconCode != null)
                            Image.network(
                              "https://openweathermap.org/img/wn/$iconCode@4x.png",
                              height: 130,
                              width: 130,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.cloud, size: 100, color: Colors.white),
                            )
                          else
                            const Icon(Icons.cloud, size: 100, color: Colors.white),

                          Text(
                            "${(weather!['main']['temp'] as num).round()}°C",
                            style: const TextStyle(
                              fontSize: 68,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          if (weather!['weather'] != null &&
                              (weather!['weather'] as List).isNotEmpty)
                            Text(
                              (weather!['weather'][0]['description'] as String).toUpperCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                          const SizedBox(height: 6),
                          Text(
                            "H: ${(weather!['main']['temp_max'] as num).round()}°C   L: ${(weather!['main']['temp_min'] as num).round()}°C",
                            style: const TextStyle(color: Colors.white70, fontSize: 15),
                          ),

                          const SizedBox(height: 25),

                          // 24-Hour / Hourly Forecast Section
                          if (forecast != null && forecast!['list'] != null) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: const Text(
                                "Hourly Forecast",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 120,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: (forecast!['list'] as List).take(10).length,
                                separatorBuilder: (context, index) => const SizedBox(width: 10),
                                itemBuilder: (context, index) {
                                  final item = forecast!['list'][index];
                                  final DateTime dt =
                                      DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
                                  final String hourStr = DateFormat('j').format(dt);
                                  final String itemIcon = item['weather'][0]['icon'];
                                  final int temp = (item['main']['temp'] as num).round();

                                  return Container(
                                    width: 75,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white12,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          hourStr,
                                          style: const TextStyle(
                                              color: Colors.white, fontSize: 13),
                                        ),
                                        Image.network(
                                          "https://openweathermap.org/img/wn/$itemIcon.png",
                                          height: 36,
                                          width: 36,
                                          errorBuilder: (context, error, stackTrace) =>
                                              const Icon(Icons.cloud,
                                                  size: 24, color: Colors.white),
                                        ),
                                        Text(
                                          "$temp°C",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 25),
                          ],

                          // Weather Detail Metrics Cards Grid
                          Row(
                            children: [
                              Expanded(
                                child: metricCard(
                                  "Humidity",
                                  "${weather!['main']['humidity']}%",
                                  Icons.water_drop_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: metricCard(
                                  "Wind Speed",
                                  "${weather!['wind']['speed']} m/s",
                                  Icons.air_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: metricCard(
                                  "Feels Like",
                                  "${(weather!['main']['feels_like'] as num).round()}°C",
                                  Icons.thermostat_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: metricCard(
                                  "Pressure",
                                  "${weather!['main']['pressure']} hPa",
                                  Icons.speed_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: metricCard(
                                  "Visibility",
                                  "${((weather!['visibility'] as num) / 1000).toStringAsFixed(1)} km",
                                  Icons.visibility_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: metricCard(
                                  "Sunrise",
                                  weather!['sys']?['sunrise'] != null
                                      ? DateFormat('hh:mm a').format(
                                          DateTime.fromMillisecondsSinceEpoch(
                                              weather!['sys']['sunrise'] * 1000),
                                        )
                                      : "--",
                                  Icons.wb_sunny_outlined,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget metricCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}