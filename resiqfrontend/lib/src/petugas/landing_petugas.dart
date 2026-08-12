import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';
import '../auth/login_screen.dart';
import 'tugas_petugas.dart';
import 'riwayat_petugas.dart';
import 'proses_petugas.dart';

class LandingPetugasScreen extends StatefulWidget {
  final String? token;
  final int? userId;
  const LandingPetugasScreen({super.key, this.token, this.userId});

  @override
  State<LandingPetugasScreen> createState() => _LandingPetugasScreenState();
}

class _LandingPetugasScreenState extends State<LandingPetugasScreen> {
  String? _token;
  String _petugasNama = 'Petugas';

  // Stats
  int _tugasHariIni = 15;
  int _totalSelesai = 8;
  int _totalSampah = 156;
  int _menungguCount = 6;
  int _berlangsungCount = 1;

  Map<String, dynamic>? _currentPickup;
  List<Map<String, dynamic>> _queueList = [];

  @override
  void initState() {
    super.initState();
    _token = widget.token;
    _loadSessionAndData();
  }

  Future<void> _loadSessionAndData() async {
    final prefs = await SharedPreferences.getInstance();
    _token ??= prefs.getString('auth_token');
    _petugasNama = prefs.getString('user_nama') ?? 'Bagus';
    await _fetchData();
  }

  Future<void> _fetchData() async {
    if (_token == null) return;
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final pickups = data['pickups'] as List? ?? [];
          
          // Filter data for current logged in Petugas
          final myId = widget.userId ?? 0;
          final myPickups = pickups.where((p) => p['petugas_id'] == myId).toList();

          // Calculate counters based on real database data
          final selesai = myPickups.where((p) => p['status'] == 'selesai').toList();
          final diterima = myPickups.where((p) => p['status'] == 'diterima').toList();
          final dijemput = myPickups.where((p) => p['status'] == 'dijemput').toList();

          double totalWeight = 0.0;
          for (var p in selesai) {
            final items = p['items'] as List? ?? [];
            for (var item in items) {
              totalWeight += double.tryParse('${item['berat_aktual'] ?? item['berat_estimasi'] ?? 0}') ?? 0.0;
            }
          }

          // Queue (upcoming)
          final queue = diterima.map((p) {
            final user = p['user'] ?? {};
            return {
              'id': p['id'],
              'code': 'PR${p['id'].toString().padLeft(3, '0')}',
              'nama': user['nama'] ?? 'Pengguna',
              'alamat': p['alamat_teks'] ?? '-',
              'jarak': '2.${p['id']} km',
              'eta': '${15 + p['id']}m ETA',
            };
          }).toList();

          // Current active pickup (either first 'dijemput' or first 'diterima')
          Map<String, dynamic>? active;
          if (dijemput.isNotEmpty) {
            active = dijemput.first;
          } else if (diterima.isNotEmpty) {
            active = diterima.first;
          }

          setState(() {
            _tugasHariIni = myPickups.length;
            _totalSelesai = selesai.length;
            _totalSampah = totalWeight.round();
            _menungguCount = diterima.length;
            _berlangsungCount = dijemput.length;
            _queueList = queue;
            if (active != null) {
              final user = active['user'] ?? {};
              final items = active['items'] as List? ?? [];
              final catNames = items.map((i) => (i['category']?['nama_kelas'] ?? '').toString()).where((s) => s.isNotEmpty).join(', ');
              final estWeight = items.fold(0.0, (sum, i) => sum + (double.tryParse('${i['berat_estimasi'] ?? 0}') ?? 0));

              _currentPickup = {
                'id': active['id'],
                'code': '#PR${active['id'].toString().padLeft(3, '0')}',
                'nama': user['nama'] ?? 'Pengguna',
                'alamat': active['alamat_teks'] ?? '-',
                'items': catNames.isNotEmpty ? catNames : 'Sampah',
                'berat': '${estWeight.toStringAsFixed(0)}kg est.',
                'status': active['status'],
              };
            } else {
              _currentPickup = null;
            }
          });
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _mulaiPickup(int id) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/$id/status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({'status': 'dijemput'}),
      );

      if (response.statusCode == 200 && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProsesPetugasScreen(
              pickupId: id,
              token: _token!,
            ),
          ),
        ).then((_) => _fetchData());
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final progressVal = _tugasHariIni > 0 ? _totalSelesai / _tugasHariIni : 0.0;
    final progressPercent = (_tugasHariIni > 0 ? (progressVal * 100).round() : 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchData,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            children: [
              const SizedBox(height: 18),
              
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi $_petugasNama!!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Selamat Datang',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/splashlogo2.png',
                        height: 60,
                        errorBuilder: (_, __, ___) => const Text(
                          'RESIQ',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.logout_rounded, color: Colors.black54),
                        onPressed: _handleLogout,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Progress Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Progress Hari Ini',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                        Text(
                          '$_totalSelesai/$_tugasHariIni ($progressPercent%)',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progressVal,
                        backgroundColor: const Color(0xFFE8F5E9),
                        color: const Color(0xFF2E7D32),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildLegendItem(Colors.green, 'Selesai: $_totalSelesai'),
                        _buildLegendItem(Colors.amber, 'Berlangsung: $_berlangsungCount'),
                        _buildLegendItem(Colors.black87, 'Menunggu: $_menungguCount'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Metrics Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Tugas Hari Ini',
                      value: '$_tugasHariIni',
                      subtitle: 'Tugas',
                      borderColor: const Color(0xFF2E7D32),
                      icon: Icons.assignment_outlined,
                      iconColor: const Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Total Selesai',
                      value: '$_totalSelesai',
                      subtitle: 'Tugas',
                      borderColor: const Color(0xFF1E88E5),
                      icon: Icons.check_circle_outline,
                      iconColor: const Color(0xFF1E88E5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Total Sampah',
                      value: '$_totalSampah',
                      subtitle: 'Kg',
                      borderColor: const Color(0xFFFF9800),
                      icon: Icons.delete_outline,
                      iconColor: const Color(0xFFFF9800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Penjemputan Sekarang
              const Text(
                'Penjemputan Sekarang',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),

              if (_currentPickup != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1E88E5), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.home, color: Color(0xFF1E88E5)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _currentPickup!['code'],
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3F2FD),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'TIBA',
                                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _currentPickup!['nama'],
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 50.0),
                        child: Text(
                          _currentPickup!['alamat'],
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 50.0),
                        child: Row(
                          children: [
                            const Icon(Icons.inventory_2_outlined, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${_currentPickup!['items']}  •  ',
                              style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.bold),
                            ),
                            const Icon(Icons.scale_outlined, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              _currentPickup!['berat'],
                              style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _mulaiPickup(_currentPickup!['id']),
                              icon: const Icon(Icons.play_arrow, size: 14, color: Colors.white),
                              label: const Text('Mulai', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.close, size: 14, color: Colors.grey),
                              label: const Text('Tolak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.black54,
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Tidak ada tugas aktif saat ini.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),

              const SizedBox(height: 24),

              // Antrian Berikutnya
              const Text(
                'Antrian Berikutnya',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),

              ..._queueList.take(3).map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.people_outline, color: Colors.orange, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item['code']} - ${item['nama']}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['alamat'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(item['jarak'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                          Text(item['eta'], style: const TextStyle(fontSize: 9, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              if (_queueList.length > 3)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TugasPetugasScreen(token: _token!, userId: widget.userId!)),
                    );
                  },
                  child: Center(
                    child: Text(
                      'Lihat ${_queueList.length - 3} tugas lainnya →',
                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Statistik Hari Ini
              const Text(
                'Statistik Hari Ini',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildStatDetailRow('Penjemputan selesai:', '$_totalSelesai/$_tugasHariIni pickup', Colors.green),
                    const SizedBox(height: 8),
                    _buildStatDetailRow('Sampah terkumpul:', '$_totalSampah kg', const Color(0xFF7C3AED)),
                    const SizedBox(height: 8),
                    _buildStatDetailRow('Waktu tersisa:', '3 jam 25 menit', const Color(0xFF1E88E5)),
                  ],
                ),
              ),

              const SizedBox(height: 100), // Spacing
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TugasPetugasScreen(token: _token!, userId: widget.userId!)),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RiwayatPetugasScreen(token: _token!, userId: widget.userId!)),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.assignment_turned_in), label: 'Tugas'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.black54)),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color borderColor,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black54)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: iconColor)),
          Text(subtitle, style: const TextStyle(fontSize: 8, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildStatDetailRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }
}
