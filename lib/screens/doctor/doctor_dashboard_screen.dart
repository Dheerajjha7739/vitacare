import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vistacare/providers/auth_provider.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  final List<Map<String, dynamic>> todayAppointments = const [
    {'patientName': 'Amit Kumar', 'time': '10:00 AM', 'status': 'upcoming'},
    {'patientName': 'Priya Singh', 'time': '11:30 AM', 'status': 'upcoming'},
    {'patientName': 'Rahul Sharma', 'time': '02:00 PM', 'status': 'completed'},
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<VistaCareAuthProvider>(context);
    final doctorName = authProvider.user?.displayName ?? "Doctor";

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, Dr. $doctorName 👋"),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Earnings Card
            Card(
              color: const Color(0xFF00A86B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet, size: 40, color: Colors.white),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Today's Earnings", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        const Text("₹4,800",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    const Spacer(),
                    const Text("View All →", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Stats
            Row(
              children: [
                Expanded(
                  child: _statCard("Today's Appointments", "8", Icons.calendar_today),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard("Total Patients", "342", Icons.people),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Schedule
            const Text("Today's Schedule", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todayAppointments.length,
              itemBuilder: (context, index) {
                final apt = todayAppointments[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(apt['patientName'][0])),
                    title: Text(apt['patientName']),
                    subtitle: Text(apt['time']),
                    trailing: Chip(
                      label: Text(apt['status'] == 'upcoming' ? 'Upcoming' : 'Completed'),
                      backgroundColor: apt['status'] == 'upcoming' ? Colors.green[100] : Colors.grey[300],
                    ),
                    onTap: () {
                      // Open appointment details / start video call
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Schedule"),
          BottomNavigationBarItem(icon: Icon(Icons.video_call), label: "Consultations"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
        currentIndex: 0,
        selectedItemColor: const Color(0xFF00A86B),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF00A86B)),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}