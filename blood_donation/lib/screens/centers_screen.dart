import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class BloodCenter {
  final String name;
  final String address;
  final String distance;
  final String openTime;

  BloodCenter({
    required this.name,
    required this.address,
    required this.distance,
    required this.openTime,
  });

  factory BloodCenter.fromJson(Map<String, dynamic> json) {
    return BloodCenter(
      name: json['name'],
      address: json['address'],
      distance: json['distance'],
      openTime: json['open_time'],
    );
  }
}

class CentersScreen extends StatefulWidget {
  const CentersScreen({super.key});

  @override
  State<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends State<CentersScreen> {
  final TextEditingController searchController = TextEditingController();

  List<BloodCenter> centers = [];
  List<BloodCenter> filteredCenters = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCenters();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredCenters = centers
          .where((c) => c.name.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> fetchCenters() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/centers'),
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          centers = data.map((e) => BloodCenter.fromJson(e)).toList();
          filteredCenters = centers;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load centers');
      }
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Pusat Donor Darah'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _searchBar(),
              const SizedBox(height: 16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredCenters.isEmpty
                    ? const Center(child: Text('Pusat donor tidak ditemukan'))
                    : ListView.separated(
                        itemCount: filteredCenters.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _centerCard(filteredCenters[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: searchController,
      decoration: InputDecoration(
        hintText: 'Cari rumah sakit atau PMI',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _centerCard(BloodCenter center) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            center.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(center.address, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.location_on, center.distance),
              const SizedBox(width: 8),
              _infoChip(Icons.access_time, center.openTime),
              const Spacer(),
              _directionButton(address: center.address),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFE53935)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _directionButton({required String address}) {
    return ElevatedButton(
      onPressed: () async {
        final query = Uri.encodeComponent(address);
        final googleUrl = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=$query&travelmode=driving',
        );

        try {
          // Coba buka Maps app dulu
          bool launched = await launchUrl(
            googleUrl,
            mode: LaunchMode.externalApplication,
          );

          if (!launched) {
            // Kalau gagal, fallback ke browser
            await launchUrl(googleUrl, mode: LaunchMode.platformDefault);
          }
        } catch (e) {
          // fallback aman kalau error
          await launchUrl(googleUrl, mode: LaunchMode.platformDefault);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE53935),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Row(
        children: const [
          Icon(Icons.directions, size: 18, color: Colors.white),
          SizedBox(width: 6),
          Text('Directions', style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
