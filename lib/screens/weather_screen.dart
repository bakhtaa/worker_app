
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/weather_provider.dart';
import '../models/weather_model.dart';

class WeatherScreen extends StatefulWidget {
const WeatherScreen({super.key});

@override
State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
final _searchCtrl = TextEditingController();
bool _initialized = false;

final Color bg = const Color(0xFF5F216C);
final Color surface = const Color(0xFF6B2A7A);

@override
void didChangeDependencies() {
super.didChangeDependencies();
if (!_initialized) {
_initialized = true;
final provider = context.read<WeatherProvider>();
_searchCtrl.text = provider.city;
provider.fetchWeather(provider.city);
}
}

@override
void dispose() {
_searchCtrl.dispose();
super.dispose();
}

void _search() {
final city = _searchCtrl.text.trim();
if (city.isEmpty) return;
context.read<WeatherProvider>().fetchWeather(city);
FocusScope.of(context).unfocus();
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: bg,
body: SafeArea(
child: Column(
children: [
_buildAppBar(context),
_buildSearchBar(),
Expanded(child: _buildBody()),
],
),
),
);
}

// ── AppBar ──
Widget _buildAppBar(BuildContext context) {
return Padding(
padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
child: Row(
children: [
GestureDetector(
onTap: () => Navigator.pop(context),
child: Container(
width: 40,
height: 40,
decoration: BoxDecoration(
color: surface,
borderRadius: BorderRadius.circular(12),
),
child: const Icon(Icons.arrow_back_ios_rounded,
color: Colors.white, size: 16),
),
),
const SizedBox(width: 14),
const Text(
'Météo',
style: TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
const Spacer(),
const Icon(Icons.wb_sunny_rounded,
color: Color(0xFFF59E0B), size: 26),
],
),
);
}

// ── Barre de recherche ──
Widget _buildSearchBar() {
return Padding(
padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
child: Row(
children: [
Expanded(
child: TextField(
controller: _searchCtrl,
style: const TextStyle(color: Colors.white),
onSubmitted: (_) => _search(),
decoration: InputDecoration(
hintText: 'Rechercher une ville...',
hintStyle:
TextStyle(color: Colors.white.withOpacity(0.3)),
prefixIcon: const Icon(Icons.search_rounded,
color: Colors.white38, size: 20),
filled: true,
fillColor: Colors.white.withOpacity(0.08),
contentPadding:
const EdgeInsets.symmetric(vertical: 14),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: BorderSide.none,
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(
color: Color(0xFFD46BFF), width: 1.5),
),
),
),
),
const SizedBox(width: 10),
GestureDetector(
onTap: _search,
child: Container(
width: 50,
height: 50,
decoration: BoxDecoration(
color: const Color(0xFFD46BFF),
borderRadius: BorderRadius.circular(12),
),
child: const Icon(Icons.search_rounded,
color: Colors.white, size: 22),
),
),
],
),
);
}

// ── Corps principal ──
Widget _buildBody() {
return Consumer<WeatherProvider>(
builder: (_, provider, __) {
if (provider.isLoading) {
return const Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
CircularProgressIndicator(color: Color(0xFFD46BFF)),
SizedBox(height: 16),
Text('Chargement météo...',
style: TextStyle(color: Colors.white38)),
],
),
);
}

if (provider.errorMsg != null) {
return _buildErrorState(provider);
}

if (provider.weather == null) {
return _buildEmptyState();
}

return _buildWeatherContent(provider);
},
);
}

// ── Contenu météo ──
Widget _buildWeatherContent(WeatherProvider provider) {
final weather = provider.weather!;
return ListView(
padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
children: [
_buildMainWeatherCard(weather),
const SizedBox(height: 16),
_buildDetailsCard(weather),
if (provider.forecast.isNotEmpty) ...[
const SizedBox(height: 16),
_buildForecastCard(provider.forecast),
],
],
);
}

// ── Carte météo principale ──
Widget _buildMainWeatherCard(Weather weather) {
return Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(
color: surface,
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white.withOpacity(0.08)),
),
child: Column(
children: [
Text(
weather.cityName,
style: const TextStyle(
color: Colors.white,
fontSize: 28,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 4),
Text(
DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now()),
style: TextStyle(
color: Colors.white.withOpacity(0.5), fontSize: 13),
),
const SizedBox(height: 20),
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Image.network(
weather.iconUrl,
width: 80,
height: 80,
errorBuilder: (_, __, ___) => const Icon(
Icons.wb_cloudy_rounded,
color: Colors.white54,
size: 80,
),
),
const SizedBox(width: 16),
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'${weather.temperature.round()}°C',
style: const TextStyle(
color: Colors.white,
fontSize: 52,
fontWeight: FontWeight.w200,
),
),
Text(
weather.description[0].toUpperCase() +
weather.description.substring(1),
style: TextStyle(
color: Colors.white.withOpacity(0.6),
fontSize: 15,
),
),
],
),
],
),
],
),
);
}

// ── Carte détails ──
Widget _buildDetailsCard(Weather weather) {
return Container(
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: surface,
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white.withOpacity(0.08)),
),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceAround,
children: [
_detailItem(
icon: Icons.water_drop_outlined,
color: const Color(0xFF38BDF8),
label: 'Humidité',
value: '${weather.humidity}%',
),
_verticalDivider(),
_detailItem(
icon: Icons.air_rounded,
color: const Color(0xFF69F0AE),
label: 'Vent',
value: '${weather.windSpeed} m/s',
),
_verticalDivider(),
_detailItem(
icon: Icons.thermostat_rounded,
color: const Color(0xFFFFC107),
label: 'Ressenti',
value: '${weather.temperature.round()}°C',
),
],
),
);
}

Widget _detailItem({
required IconData icon,
required Color color,
required String label,
required String value,
}) {
return Column(
children: [
Container(
width: 40,
height: 40,
decoration: BoxDecoration(
color: color.withOpacity(0.15),
borderRadius: BorderRadius.circular(10),
),
child: Icon(icon, color: color, size: 20),
),
const SizedBox(height: 8),
Text(value,
style: const TextStyle(
color: Colors.white,
fontSize: 15,
fontWeight: FontWeight.bold)),
const SizedBox(height: 2),
Text(label,
style: TextStyle(
color: Colors.white.withOpacity(0.5), fontSize: 11)),
],
);
}

Widget _verticalDivider() => Container(
height: 50,
width: 1,
color: Colors.white.withOpacity(0.1),
);

// ── Carte prévisions 5 jours ──
Widget _buildForecastCard(List<ForecastDay> forecast) {
return Container(
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: surface,
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white.withOpacity(0.08)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Container(
width: 36,
height: 36,
decoration: BoxDecoration(
color: const Color(0xFFD46BFF).withOpacity(0.15),
borderRadius: BorderRadius.circular(10),
),
child: const Icon(Icons.calendar_month_rounded,
color: Color(0xFFD46BFF), size: 18),
),
const SizedBox(width: 10),
const Text(
'Prévisions 5 jours',
style: TextStyle(
color: Colors.white,
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
],
),
const SizedBox(height: 16),
...forecast.map((day) => _forecastRow(day)),
],
),
);
}

Widget _forecastRow(ForecastDay day) {
return Container(
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.05),
borderRadius: BorderRadius.circular(10),
),
child: Row(
children: [
SizedBox(
width: 90,
child: Text(
DateFormat('EEE d MMM', 'fr_FR').format(day.date),
style: TextStyle(
color: Colors.white.withOpacity(0.7), fontSize: 13),
),
),
Image.network(
day.iconUrl,
width: 32,
height: 32,
errorBuilder: (_, __, ___) => const Icon(
Icons.wb_cloudy_rounded,
color: Colors.white38,
size: 28),
),
const SizedBox(width: 8),
Expanded(
child: Text(
day.description[0].toUpperCase() +
day.description.substring(1),
style: TextStyle(
color: Colors.white.withOpacity(0.5), fontSize: 12),
overflow: TextOverflow.ellipsis,
),
),
Text(
'${day.minTemp.round()}° / ${day.maxTemp.round()}°',
style: const TextStyle(
color: Colors.white,
fontSize: 13,
fontWeight: FontWeight.w600,
),
),
],
),
);
}

// ── État erreur ──
Widget _buildErrorState(WeatherProvider provider) {
return Center(
child: Padding(
padding: const EdgeInsets.all(32),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Container(
width: 70,
height: 70,
decoration: BoxDecoration(
color: Colors.redAccent.withOpacity(0.15),
shape: BoxShape.circle,
),
child: const Icon(Icons.cloud_off_rounded,
color: Colors.redAccent, size: 34),
),
const SizedBox(height: 16),
const Text(
'Oups !',
style: TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
Text(
provider.errorMsg!,
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.white.withOpacity(0.5), fontSize: 14),
),
const SizedBox(height: 24),
ElevatedButton.icon(
onPressed: () => provider.fetchWeather(provider.city),
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFFD46BFF),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12)),
),
icon: const Icon(Icons.refresh_rounded, color: Colors.white),
label: const Text('Réessayer',
style: TextStyle(color: Colors.white)),
),
],
),
),
);
}

// ── État vide ──
Widget _buildEmptyState() {
return Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(Icons.search_rounded,
size: 64, color: Colors.white.withOpacity(0.15)),
const SizedBox(height: 16),
Text(
'Recherchez une ville',
style: TextStyle(
color: Colors.white.withOpacity(0.3), fontSize: 16),
),
],
),
);
}
}
