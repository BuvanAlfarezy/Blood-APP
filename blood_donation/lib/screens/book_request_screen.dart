import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BookRequestScreen extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? requestData;

  const BookRequestScreen({super.key, this.isEdit = false, this.requestData});

  @override
  State<BookRequestScreen> createState() => _BookRequestScreenState();
}

class _BookRequestScreenState extends State<BookRequestScreen> {
  String? selectedBloodType;
  int quantity = 1;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final contactController = TextEditingController();
  final notesController = TextEditingController();

  final List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  @override
  void initState() {
    super.initState();

    // PREFILL DATA SAAT EDIT
    if (widget.isEdit && widget.requestData != null) {
      final r = widget.requestData!;
      selectedBloodType = r['bloodType'];
      quantity = r['quantity'];
      nameController.text = r['name'];
      locationController.text = r['location'];
      contactController.text = r['contact'];
      notesController.text = r['notes'] ?? '';
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    contactController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    setState(() => _isLoading = true);

    try {
      final uri = widget.isEdit
          ? Uri.parse(
              'http://10.0.2.2:8000/api/blood-requests/${widget.requestData!['id']}',
            )
          : Uri.parse('http://10.0.2.2:8000/api/blood-requests');

      final response = await (widget.isEdit ? http.put : http.post)(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'blood_type': selectedBloodType,
          'name': nameController.text,
          'location': locationController.text,
          'contact': contactController.text,
          'quantity': quantity,
          'notes': notesController.text,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEdit
                  ? 'Request berhasil diupdate ✏️'
                  : 'Request darah berhasil dibuat 🩸',
            ),
            backgroundColor: Colors.green,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 700));
        if (mounted) Navigator.pop(context, true);
      } else {
        final msg = json.decode(response.body)['message'] ?? 'Request gagal';
        _showError(msg);
      }
    } catch (_) {
      _showError('Koneksi bermasalah');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            pinned: true,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: const [Color(0xFFE53935), Color(0xFFFF8A80)],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.isEdit
                            ? 'Edit Permintaan Darah'
                            : 'Buat Permintaan Darah',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ajukan permintaan darah tanpa ribet',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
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
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                /// BLOOD TYPE
                const Text(
                  'Golongan Darah yang Dibutuhkan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: bloodTypes.length,
                  itemBuilder: (context, index) {
                    final type = bloodTypes[index];
                    final selected = selectedBloodType == type;

                    return GestureDetector(
                      onTap: () => setState(() => selectedBloodType = type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFE53935)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFE53935)
                                : Colors.grey.shade400,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            type,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: selected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Jumlah',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    _qtyButton(
                      icon: Icons.remove,
                      onTap: () {
                        if (quantity > 1) setState(() => quantity--);
                      },
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '$quantity',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 16),
                    _qtyButton(
                      icon: Icons.add,
                      onTap: () => setState(() => quantity++),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                /// FORM
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _inputField(
                        controller: nameController,
                        label: 'Nama Penerima',
                        icon: Icons.local_hospital,
                      ),
                      const SizedBox(height: 16),
                      _inputField(
                        controller: locationController,
                        label: 'Lokasi Penerima',
                        icon: Icons.location_on,
                      ),
                      const SizedBox(height: 16),
                      _inputField(
                        controller: contactController,
                        label: 'Nomor Penerima',
                        icon: Icons.contact_phone,
                      ),
                      const SizedBox(height: 16),
                      _inputField(
                        controller: notesController,
                        label: 'Catatan Tambahan',
                        icon: Icons.note,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),

      /// SUBMIT BUTTON
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _isLoading
              ? null
              : () async {
                  if (selectedBloodType == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pilih golongan darah dulu'),
                      ),
                    );
                    return;
                  }
                  if (_formKey.currentState!.validate()) {
                    await _submitRequest();
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            widget.isEdit ? 'Simpan Perubahan' : 'Simpan Permintaan',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFE53935)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935)),
        ),
      ),
    );
  }
}
