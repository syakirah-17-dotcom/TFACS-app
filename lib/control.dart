import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IotControlPage extends StatefulWidget {
  const IotControlPage({super.key});

  @override
  State<IotControlPage> createState() => _IotControlPageState();
}

class _IotControlPageState extends State<IotControlPage> {


  final DatabaseReference _feederRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://tfacs-iot-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref().child('feeder');


  final DatabaseReference _buzzerRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://tfacs-iot-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref().child('buzzer');


  bool _loading = true;
  String lastFeedTime = '-';
  int totalFeeds = 0;
  String currentStatus = 'idle';
  String buzzerStatus = 'off'; // Status Buzzer

  @override
  void initState() {
    super.initState();
    _listenToControllers();
  }

  void _listenToControllers() {

    _feederRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null && mounted) {
        setState(() {
          currentStatus = data['command']?.toString() ?? 'idle';
          totalFeeds = data['totalFeeds'] ?? 0;
          if (data['log'] != null) {
            lastFeedTime = data['log']['lastFedTime']?.toString() ?? '-';
          }
          _loading = false;
        });
      }
    });


    _buzzerRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null && mounted) {
        setState(() {
          buzzerStatus = data['command']?.toString() ?? 'off';
        });
      }
    });
  }


  Future<void> _feedNow() async {
    await _feederRef.update({'command': 'feed_now'});
    _showSnackBar('🐟 Manual Feeding Triggered!', const Color(0xFF1976D2));
  }


  Future<void> _toggleBuzzer(String val) async {
    await _buzzerRef.update({'command': val});
    _showSnackBar(val == 'on' ? '🔊 Buzzer Turned ON' : '🔇 Buzzer Turned OFF',
        val == 'on' ? Colors.orange : Colors.grey);
  }

  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F6FF),
      appBar: AppBar(
        title: Text('Control Center', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1976D2)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildStatusHeader(),
            const SizedBox(height: 25),


            Row(
              children: [
                Expanded(child: _buildStatCard(Icons.confirmation_number_outlined, 'Total Feeds', '$totalFeeds', Colors.orange)),
                const SizedBox(width: 15),
                Expanded(child: _buildStatCard(Icons.history, 'Last Feed', lastFeedTime, Colors.blue)),
              ],
            ),

            const SizedBox(height: 30),


            _buildSectionTitle('Fish Feeder (Actuator 1)'),
            const SizedBox(height: 15),
            _buildManualFeedButton(),

            const SizedBox(height: 40),

            
            _buildSectionTitle('Manual Buzzer (Actuator 2)'),
            const SizedBox(height: 15),
            _buildBuzzerControl(),

            const SizedBox(height: 40),
            Text('Firebase Realtime Controller Active', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1976D2))),
    );
  }

  Widget _buildStatusHeader() {
    bool isFeeding = currentStatus == 'feed_now';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      decoration: BoxDecoration(
        color: isFeeding ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isFeeding ? Colors.green : Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isFeeding ? Icons.sync : Icons.check_circle_outline, size: 16, color: isFeeding ? Colors.green : Colors.grey),
          const SizedBox(width: 8),
          Text(isFeeding ? 'Feeder Active...' : 'System Ready', style: GoogleFonts.poppins(fontSize: 12, color: isFeeding ? Colors.green : Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildManualFeedButton() {
    bool isFeeding = currentStatus == 'feed_now';
    return Center(
      child: GestureDetector(
        onTap: isFeeding ? null : _feedNow,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            color: isFeeding ? Colors.grey.shade300 : const Color(0xFF1976D2),
            shape: BoxShape.circle,
            boxShadow: isFeeding ? [] : [BoxShadow(color: const Color(0xFF1976D2).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.restaurant, color: Colors.white, size: 40),
              const SizedBox(height: 8),
              Text(isFeeding ? 'FEEDING' : 'FEED NOW', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuzzerControl() {
    bool isOn = buzzerStatus == 'on';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: isOn ? Colors.orange.shade50 : Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                child: Icon(isOn ? Icons.volume_up : Icons.volume_off, color: isOn ? Colors.orange : Colors.grey),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buzzer System', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  Text(isOn ? 'Status: Ringing' : 'Status: Silent', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          Switch(
            value: isOn,
            activeColor: Colors.orange,
            onChanged: (bool value) {
              _toggleBuzzer(value ? 'on' : 'off');
            },
          ),
        ],
      ),
    );
  }
}