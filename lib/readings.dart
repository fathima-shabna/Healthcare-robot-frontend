import 'package:carepulseapp/login.dart';
import 'package:carepulseapp/loginApi.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ViewReadingsPage extends StatefulWidget {
  const ViewReadingsPage({super.key});

  @override
  State<ViewReadingsPage> createState() => _ViewReadingsPageState();
}

class _ViewReadingsPageState extends State<ViewReadingsPage> {
  final Dio _dio = Dio();
  bool _loading = true;
  String? _error;

  double? heartRate;
  double? oxygenLevel;
  double? temperature;

  @override
  void initState() {
    super.initState();
    fetchReadings();
  }

  Future<void> fetchReadings() async {
  try {
    setState(() {
      _loading = true;
      _error = null;
    });

    final response = await _dio.get('$baseUrl/api/readings/$lid');
    print(response.data);

    if (response.statusCode == 200) {
      final data = response.data;

      if (data is List && data.isNotEmpty) {
        // Get the most recent reading (assuming API sends latest first)
        final latest = data.last;

        setState(() {
          heartRate = double.tryParse(latest['heart'].toString());
          oxygenLevel = double.tryParse(latest['oxygen'].toString());
          temperature = double.tryParse(latest['temperature'].toString());
          _loading = false;
        });
      } else {
        throw Exception('No readings available');
      }
    } else {
      throw Exception('Failed to load readings');
    }
  } catch (e) {
    setState(() {
      _error = e.toString();
      _loading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('Health Readings'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error: $_error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text("Retry"),
                        onPressed: fetchReadings,
                      )
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchReadings,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildReadingCard(
                        title: 'Heart Rate',
                        value: heartRate != null
                            ? '${heartRate!.toStringAsFixed(1)} bpm'
                            : 'N/A',
                        icon: Icons.favorite,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 16),
                      _buildReadingCard(
                        title: 'Oxygen Level',
                        value: oxygenLevel != null
                            ? '${oxygenLevel!.toStringAsFixed(1)} %'
                            : 'N/A',
                        icon: Icons.bubble_chart,
                        color: Colors.blueAccent,
                      ),
                      const SizedBox(height: 16),
                      _buildReadingCard(
                        title: 'Temperature',
                        value: temperature != null
                            ? '${temperature!.toStringAsFixed(1)} °C'
                            : 'N/A',
                        icon: Icons.thermostat,
                        color: Colors.orangeAccent,
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildReadingCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700])),
                const SizedBox(height: 6),
                Text(value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
