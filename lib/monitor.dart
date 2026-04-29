import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IotMonitoringPage extends StatefulWidget {
  const IotMonitoringPage({super.key});

  @override
  State<IotMonitoringPage> createState() => _IotMonitoringPageState();
}

class _IotMonitoringPageState extends State<IotMonitoringPage> {

  final DatabaseReference _dbRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://tfacs-iot-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref().child('sensors/current');


  double temp       = 0;
  double ph         = 0;
  double turbidity  = 0;
  double waterLevel = 0;
  bool   isLoading  = true;


  final Color tempColor = const Color(0xFFFF7043);
  final Color phColor = const Color(0xFF1976D2);
  final Color turbColor = const Color(0xFF0288D1);
  final Color levelColor = const Color(0xFF039BE5);

  @override
  void initState() {
    super.initState();
    _listenToSensors();
  }

  void _listenToSensors() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;

      if (data != null && mounted) {
        setState(() {
          temp       = double.tryParse(data['temperature'].toString()) ?? 0;
          ph         = double.tryParse(data['ph'].toString()) ?? 0;
          turbidity  = double.tryParse(data['turbidity'].toString()) ?? 0;
          waterLevel = double.tryParse(data['waterLevel'].toString()) ?? 0;
          isLoading = false;
        });
      }
    }, onError: (error) {
      debugPrint('FIREBASE ERROR: $error');
    });
  }


  Map<String, dynamic> _phStatus(double v) {
    if (v < 6.5) return {'label': 'Acidic', 'color': Colors.orange.shade400};
    if (v <= 8.5) return {'label': 'Optimal', 'color': Colors.green.shade500};
    return {'label': 'Alkaline', 'color': Colors.red.shade400};
  }

  Map<String, dynamic> _tempStatus(double v) {
    if (v < 25) return {'label': 'Cold', 'color': Colors.blue.shade400};
    if (v <= 30) return {'label': 'Optimal', 'color': Colors.green.shade500};
    return {'label': 'Hot', 'color': Colors.red.shade400};
  }

  Map<String, dynamic> _turbStatus(double v) {
    if (v <= 25) return {'label': 'Clear', 'color': Colors.green.shade500};
    if (v <= 60) return {'label': 'Moderate', 'color': Colors.orange.shade400};
    return {'label': 'Turbid', 'color': Colors.red.shade400};
  }

  Map<String, dynamic> _levelStatus(double v) {
    if (v <= 10) return {'label': 'Full', 'color': Colors.green.shade500};
    if (v <= 25) return {'label': 'Moderate', 'color': Colors.orange.shade400};
    return {'label': 'Low', 'color': Colors.red.shade400};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F6FF),
      appBar: AppBar(
        title: Text('Aqua Care Monitoring', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.circle, color: Color(0xFF69F0AE), size: 10),
                const SizedBox(width: 6),
                Text('LIVE', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Real-time Analysis', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // GRID KAD SENSOR
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _buildSensorCard('Temperature', '${temp.toStringAsFixed(1)}°C', Icons.thermostat, _tempStatus(temp), tempColor),
                _buildSensorCard('pH Level', ph.toStringAsFixed(2), Icons.science, _phStatus(ph), phColor),
                _buildSensorCard('Turbidity', '${turbidity.toStringAsFixed(1)} NTU', Icons.water_drop, _turbStatus(turbidity), turbColor),
                _buildSensorCard('Water Level', '${waterLevel.toStringAsFixed(1)} cm', Icons.layers, _levelStatus(waterLevel), levelColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard(String label, String value, IconData icon, Map<String, dynamic> status, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: status['color'].withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(status['label'], style: TextStyle(color: status['color'], fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}