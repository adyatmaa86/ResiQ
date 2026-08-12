import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../config/config.dart';
import '../config/session.dart';
import 'kamera_bukti.dart';

class ProsesPetugasScreen extends StatefulWidget {
  final int pickupId;
  final String token;
  const ProsesPetugasScreen({super.key, required this.pickupId, required this.token});

  @override
  State<ProsesPetugasScreen> createState() => _ProsesPetugasScreenState();
}

class _ProsesPetugasScreenState extends State<ProsesPetugasScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  final List<File> _uploadedImages = [];

  String _userName = 'Ibu Sumi Handayani';
  String _userPhone = '0812-456-7890';
  String _userAddress = 'Jl. Merdeka 42, Klaten';
  double? _latitude;
  double? _longitude;

  List<Map<String, dynamic>> _items = [];
  final TextEditingController _notesController = TextEditingController();
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
    _startLocationSharing();
  }

  void _startLocationSharing() {
    _locationTimer?.cancel();
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _sendLocation();
    });
    _sendLocation();
  }

  Future<void> _sendLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      if (!mounted) return;

      await http
          .post(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}/lokasi-petugas',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer ${widget.token}',
            },
            body: jsonEncode({
              'latitude': position.latitude,
              'longitude': position.longitude,
            }),
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  Future<void> _fetchDetails() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final pickup = data['pickup'];
          final user = pickup['user'] ?? {};
          final rawItems = pickup['items'] as List? ?? [];

          final mappedItems = rawItems.map((item) {
            final category = item['category'] ?? {};
            final est = double.tryParse('${item['berat_estimasi'] ?? 0}') ?? 0.0;
            return {
              'id': item['id'],
              'name': (category['nama_kelas'] ?? 'Sampah').toString().toUpperCase(),
              'estimasi': est,
              'aktual': est, // Default aktual to estimasi
            };
          }).toList();

          setState(() {
            _userName = user['nama'] ?? 'Ibu Sumi Handayani';
            _userPhone = user['nomor_hp'] ?? '0812-456-7890';
            _userAddress = pickup['alamat_teks'] ?? 'Jl. Merdeka 42, Klaten';
            _latitude = double.tryParse('${pickup['latitude'] ?? ''}');
            _longitude = double.tryParse('${pickup['longitude'] ?? ''}');
            _items = mappedItems;
            _isLoading = false;
          });
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  double get _totalAktual {
    return _items.fold(0.0, (sum, item) => sum + item['aktual']);
  }

  Future<void> _pickImage() async {
    try {
      final path = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => const KameraBuktiScreen(),
        ),
      );
      if (path != null && mounted) {
        setState(() {
          _uploadedImages.add(File(path));
        });
      }
    } catch (_) {}
  }
  Future<void> _selesaikanPickup() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      // Map items to send actual weights
      final itemsPayload = _items.map((item) {
        return {
          'id': item['id'],
          'berat_aktual': item['aktual'],
        };
      }).toList();

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}/status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'status': 'selesai',
          'items': itemsPayload,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Penjemputan berhasil diselesaikan!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        if (await handleUnauthorized(response.statusCode)) return;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menyelesaikan penjemputan.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _batalkanPickup() async {
    if (_isSaving) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Penjemputan?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: const Text('Apakah Anda yakin ingin membatalkan tugas penjemputan ini?', style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tidak', style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya, Batalkan', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _isSaving = true);

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}/status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({'status': 'dibatalkan'}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Penjemputan telah dibatalkan.'), backgroundColor: Colors.red),
        );
        Navigator.pop(context);
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _locationTimer = null;
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      appBar: AppBar(
        title: const Text(
          'Proses Penjemputan',
          style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Top progress green bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Expanded(
                          child: Text(
                            'Estimasi Waktu Penjemputan: ⏳ 12 menit',
                            style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Pickup Progress: 3/12 selesai (25%)',
                          style: TextStyle(fontSize: 9, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // User card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFF1E88E5).withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: Color(0xFF1E88E5)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userName,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _userPhone,
                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _userAddress,
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.chat_bubble_outline, size: 12, color: Color(0xFF1E88E5)),
                          label: const Text('Pesan', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF1E88E5),
                            side: const BorderSide(color: Color(0xFF1E88E5)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Map Preview
                  const Text(
                    'Detail Lokasi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 180,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                          width: 1.5),
                    ),
                    child: _latitude != null && _longitude != null
                        ? Stack(
                            children: [
                              FlutterMap(
                                options: MapOptions(
                                  initialCenter: LatLng(_latitude!, _longitude!),
                                  initialZoom: 15.0,
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'com.resiq.app',
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      Marker(
                                        point: LatLng(_latitude!, _longitude!),
                                        width: 50,
                                        height: 50,
                                        child: const Icon(
                                          Icons.location_pin,
                                          color: Color(0xFF2E7D32),
                                          size: 50,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Positioned(
                                bottom: 8,
                                left: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          color: Color(0xFF2E7D32), size: 13),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          _userAddress,
                                          style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.black87),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Container(
                            color: const Color(0xFFE8F5E9),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_on,
                                    color: Color(0xFF2E7D32), size: 36),
                                const SizedBox(height: 8),
                                const Text(
                                  'Lokasi Penjemputan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _userAddress,
                                  textAlign: TextAlign.center,
                                  style:
                                      const TextStyle(fontSize: 11, color: Colors.black54),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Estimasi Sampah
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDE7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.yellow.shade700, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📦 Estimasi Sampah yang Akan Dijemput',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _items.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.inventory_2_outlined, size: 14, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${item['name']}: ',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${item['estimasi'].toStringAsFixed(0)} kg',
                                    style: const TextStyle(fontSize: 10, color: Colors.black87, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        const Text(
                          'AI Confidence: 92% • Foto dikirim pengguna',
                          style: TextStyle(fontSize: 9, color: Colors.grey, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Verifikasi Sampah di Lokasi
                  const Text(
                    '✓ Verifikasi Sampah di Lokasi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),

                  ...List.generate(_items.length, (index) {
                    final item = _items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              item['name'],
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    if (item['aktual'] > 0) {
                                      setState(() {
                                        item['aktual'] = (item['aktual'] - 1).clamp(0, 999.0);
                                      });
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                                    child: const Icon(Icons.remove, size: 14),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 10),
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${item['aktual'].toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      item['aktual'] = (item['aktual'] + 1).clamp(0, 999.0);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                                    child: const Icon(Icons.add, size: 14),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('kg', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),

                  // Total weight
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Berat Aktual', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                        Text('${_totalAktual.toStringAsFixed(0)} kg', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Notes input
                  const Text('Catatan', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _notesController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Kemasan sedotan, plastik kemasan',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Upload Bukti
                  const Text('📸 Upload Foto Bukti', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 4),
                  const Text(
                    'Ambil foto sebagai bukti penjemputan sampah',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      // Tampilkan foto-foto yang sudah diambil
                      ..._uploadedImages.asMap().entries.map((entry) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                entry.value,
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => _uploadedImages.removeAt(entry.key)),
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 12),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                      // Tombol tambah foto
                      if (_uploadedImages.length < 4)
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF1E88E5), width: 1.5),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.camera_alt, color: Color(0xFF1E88E5), size: 28),
                                SizedBox(height: 4),
                                Text('Ambil Foto', style: TextStyle(fontSize: 9, color: Color(0xFF1E88E5), fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_uploadedImages.length}/4 foto diupload • Minimum 1 foto bukti',
                    style: TextStyle(
                      fontSize: 9,
                      color: _uploadedImages.isEmpty ? Colors.redAccent : Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _batalkanPickup,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('✕ Batal Penjemputan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _selesaikanPickup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: _isSaving
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('✓ Selesaikan Pickup', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

}

