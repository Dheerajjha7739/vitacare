import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:vistacare/providers/auth_provider.dart';
import 'package:vistacare/screens/patient/doctor_list_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'title': 'General Physician', 'icon': 'assets/icons/stethoscope.svg', 'color': Colors.blue},
    {'title': 'Dermatologist', 'icon': 'assets/icons/skin.svg', 'color': Colors.pink},
    {'title': 'Cardiologist', 'icon': 'assets/icons/heart.svg', 'color': Colors.red},
    {'title': 'Pediatrician', 'icon': 'assets/icons/baby.svg', 'color': Colors.green},
    {'title': 'Neurologist', 'icon': 'assets/icons/brain.svg', 'color': Colors.purple},
    {'title': 'Orthopedic', 'icon': 'assets/icons/bone.svg', 'color': Colors.orange},
  ];

  final List<Map<String, dynamic>> topDoctors = const [
    {
      'name': 'Dr. Sarah Johnson',
      'specialty': 'Cardiologist',
      'rating': 4.8,
      'reviews': 320,
      'fee': 800,
      'image': 'https://randomuser.me/api/portraits/women/44.jpg',
    },
    {
      'name': 'Dr. Michael Chen',
      'specialty': 'Dermatologist',
      'rating': 4.9,
      'reviews': 450,
      'fee': 700,
      'image': 'https://randomuser.me/api/portraits/men/32.jpg',
    },
    {
      'name': 'Dr. Priya Sharma',
      'specialty': 'General Physician',
      'rating': 4.7,
      'reviews': 280,
      'fee': 500,
      'image': 'https://randomuser.me/api/portraits/women/68.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<VistaCareAuthProvider>(context);
    final userName = authProvider.user?.displayName ?? "Patient";

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hello, $userName 👋", style: const TextStyle(fontSize: 18)),
            const Text("Find your doctor", style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
        actions: [
          IconButton(
            icon: const CircleAvatar(
              backgroundImage: NetworkImage('https://randomuser.me/api/portraits/men/1.jpg'),
            ),
            onPressed: () {
              // Profile screen later
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search doctors, specialties...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: const Icon(Icons.mic),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onTap: () {
                // Open search screen later
              },
            ),
            const SizedBox(height: 24),

            // Categories
            const Text("Specialties", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return GestureDetector(
                    onTap: () {
                      // Navigate to DoctorListScreen with specialty filter
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DoctorListScreen(specialty: cat['title']),
                        ),
                      );
                    },
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: (cat['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: (cat['color'] as Color).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: SvgPicture.asset(
                              cat['icon'],
                              height: 40,
                              colorFilter: ColorFilter.mode(cat['color'], BlendMode.srcIn),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cat['title'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // Top Doctors
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Top Doctors", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(onPressed: () {}, child: const Text("See all")),
              ],
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topDoctors.length,
              itemBuilder: (context, index) {
                final doctor = topDoctors[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: doctor['image'],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const CircularProgressIndicator(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(doctor['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(doctor['specialty'], style: const TextStyle(color: Colors.grey)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 20),
                                  Text("${doctor['rating']} (${doctor['reviews']} reviews)"),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text("₹${doctor['fee']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00A86B))),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                // Navigate to Doctor Profile & Booking
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text("Book Now"),
                            ),
                          ],
                        ),
                      ],
                    ),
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
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Appointments"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
        currentIndex: 0,
        selectedItemColor: const Color(0xFF00A86B),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // Handle navigation later
        },
      ),
    );
  }
}