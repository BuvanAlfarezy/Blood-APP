import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'book_request_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  List<Map<String, dynamic>> myRequests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  // ================= FETCH DATA =================
  Future<void> _fetchRequests() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/blood-requests'),
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        setState(() {
          myRequests = data
              .map(
                (e) => {
                  'id': e['id'],
                  'bloodType': e['blood_type'],
                  'name': e['name'],
                  'location': e['location'],
                  'contact': e['contact'],
                  'quantity': e['quantity'],
                  'status': e['status'],
                  'notes': e['notes'],
                  'createdAt': e['created_at'] ?? 'Just now',
                },
              )
              .toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ================= DELETE =================
  Future<void> _cancelRequest(BuildContext context, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.0.2.2:8000/api/blood-requests/$id'),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Permintaan dibatalkan')));
        _fetchRequests();
      } else {
        final msg = json.decode(response.body)['message'];
        throw Exception(msg);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _confirmCancel(BuildContext context, int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Permintaan?'),
        content: const Text('Request yang dibatalkan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _cancelRequest(context, id);
    }
  }

  // ================= EDIT =================
  Future<void> _editRequest(
    BuildContext context,
    Map<String, dynamic> request,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookRequestScreen(isEdit: true, requestData: request),
      ),
    );

    if (result == true) {
      _fetchRequests();
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 140,
                  pinned: true,
                  foregroundColor: Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFE53935), Color(0xFFFF8A80)],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(25),
                          bottomRight: Radius.circular(25),
                        ),
                      ),
                      child: const SafeArea(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Permintaan Saya',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Pantau permintaan donor darah Anda',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: myRequests.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _emptyState(),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) =>
                                _requestCard(context, myRequests[index]),
                            childCount: myRequests.length,
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _requestCard(BuildContext context, Map<String, dynamic> request) {
    final statusColor = _statusColor(request['status']);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Golongan Darah ${request['bloodType']}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _statusBadge(request['status'], statusColor),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.local_hospital, request['name']),
          _infoRow(Icons.location_on, request['location']),
          _infoRow(Icons.contact_phone, request['contact']),
          _infoRow(Icons.bloodtype, '${request['quantity']} bag(s)'),
          const SizedBox(height: 12),
          Text(
            'Created ${request['createdAt']}',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showDetail(context, request),
                  child: const Text('Detail'),
                ),
              ),
              const SizedBox(width: 12),
              if (request['status'] == 'Diproses') ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _editRequest(context, request),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _confirmCancel(context, request['id']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Batal'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFE53935)),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget _emptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.inbox, size: 100, color: Colors.grey),
        SizedBox(height: 16),
        Text(
          'No Requests Yet',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text('Anda belum membuat permintaan darah'),
      ],
    );
  }

  void _showDetail(BuildContext context, Map<String, dynamic> request) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _infoRow(Icons.bloodtype, request['bloodType']),
            _infoRow(Icons.local_hospital, request['name']),
            _infoRow(Icons.contact_phone, request['contact']),
            _infoRow(Icons.location_on, request['location']),
            if (request['notes'] != null)
              _infoRow(Icons.notes, request['notes']),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Expired':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
