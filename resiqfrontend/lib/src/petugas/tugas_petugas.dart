import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../config/session.dart';
import 'landing_petugas.dart';
import 'riwayat_petugas.dart';
import 'proses_petugas.dart';

class TugasPetugasScreen extends StatefulWidget {
  final String token;
  final int userId;
  const TugasPetugasScreen({super.key, required this.token, required this.userId});

  @override
  State<TugasPetugasScreen> createState() => _TugasPetugasScreenState();
}

class _TugasPetugasScreenState extends State<TugasPetugasScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _waitingTasks = [];
  List<Map<String, dynamic>> _completedTasks = [];
  String _selectedFilter = 'Semua';
  
  int _totalCount = 0;
  int _dijadwalkanCount = 0;
  int _berlangsungCount = 0;

  List<Map<String, dynamic>> get _filteredWaitingTasks {
    if (_selectedFilter == 'Dijadwalkan') {
      return _waitingTasks.where((t) => t['status'] == 'diterima').toList();
    } else if (_selectedFilter == 'Berlangsung') {
      return _waitingTasks.where((t) => t['status'] == 'dijemput').toList();
    }
    return _waitingTasks;
  }

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  Future<void> _fetchTasks() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final pickups = data['pickups'] as List? ?? [];
          final myPickups = pickups.where((p) => p['petugas_id'] == widget.userId).toList();

          final selesai = myPickups.where((p) => p['status'] == 'selesai').toList();
          final menunggu = myPickups.where((p) => p['status'] == 'menunggu' || p['status'] == 'diterima' || p['status'] == 'dijemput').toList();

          // Map Menunggu/Berlangsung/Dijadwalkan
          final waiting = menunggu.map((p) {
            final user = p['user'] ?? {};
            final items = p['items'] as List? ?? [];
            final catNames = items.map((i) => (i['category']?['nama_kelas'] ?? '').toString()).where((s) => s.isNotEmpty).join(', ');
            final estWeight = items.fold(0.0, (sum, i) => sum + (double.tryParse('${i['berat_estimasi'] ?? 0}') ?? 0));

            return {
              'id': p['id'],
              'code': 'PR${p['id'].toString().padLeft(3, '0')}',
              'nama': user['nama'] ?? 'Pengguna',
              'alamat': p['alamat_teks'] ?? '-',
              'items': catNames.isNotEmpty ? catNames : 'Sampah',
              'berat': '${estWeight.toStringAsFixed(0)}kg est.',
              'status': p['status'], // 'menunggu', 'diterima', 'dijemput'
            };
          }).toList();

          // Map Selesai
          final completed = selesai.map((p) {
            final items = p['items'] as List? ?? [];
            final catNames = items.map((i) => (i['category']?['nama_kelas'] ?? '').toString()).where((s) => s.isNotEmpty).join(', ');
            final totalWeight = items.fold(0.0, (sum, i) => sum + (double.tryParse('${i['berat_aktual'] ?? i['berat_estimasi'] ?? 0}') ?? 0));
            final timeStr = p['jadwal'] != null ? DateTime.tryParse(p['jadwal']) : null;
            final formattedTime = timeStr != null ? '${timeStr.hour.toString().padLeft(2, '0')}:${timeStr.minute.toString().padLeft(2, '0')}' : '12:00';

            return {
              'code': 'PR${p['id'].toString().padLeft(3, '0')}',
              'waktu': formattedTime,
              'berat': '${totalWeight.toStringAsFixed(0)}kg',
              'kategori': catNames.isNotEmpty ? catNames : 'Sampah',
            };
          }).toList();

          setState(() {
            _waitingTasks = waiting;
            _completedTasks = completed;
            _totalCount = myPickups.length;
            _dijadwalkanCount = myPickups.where((p) => p['status'] == 'diterima').length;
            _berlangsungCount = myPickups.where((p) => p['status'] == 'dijemput').length;
            _isLoading = false;
          });
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startTask(int id) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/$id/status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({'status': 'dijemput'}),
      );

      if (response.statusCode == 200 && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProsesPetugasScreen(
              pickupId: id,
              token: widget.token,
            ),
          ),
        ).then((_) => _fetchTasks());
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}
  }

  void _openProses(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProsesPetugasScreen(
          pickupId: id,
          token: widget.token,
        ),
      ),
    ).then((_) => _fetchTasks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _fetchTasks,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  children: [
                    const SizedBox(height: 24),
                    
                    // Title
                    const Text(
                      'Tugas',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola dan selesaikan Penjemputan Sampah',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Filter Pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill('Semua', _selectedFilter == 'Semua', count: _totalCount),
                          const SizedBox(width: 8),
                          _buildFilterPill('Dijadwalkan', _selectedFilter == 'Dijadwalkan', count: _dijadwalkanCount, color: Colors.orange.shade700),
                          const SizedBox(width: 8),
                          _buildFilterPill('Berlangsung', _selectedFilter == 'Berlangsung', count: _berlangsungCount, color: const Color(0xFF1E88E5)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section Tugas Menunggu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tugas Menunggu (${_filteredWaitingTasks.length})',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const Text(
                          'Urutkan',
                          style: TextStyle(fontSize: 11, color: Color(0xFF1E88E5), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ...List.generate(_filteredWaitingTasks.length, (index) {
                      final task = _filteredWaitingTasks[index];
                      final isBerlangsung = task['status'] == 'dijemput';
                      final isDijadwalkan = task['status'] == 'diterima';

                      return GestureDetector(
                        onTap: isBerlangsung ? () => _openProses(task['id']) : null,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isBerlangsung ? const Color(0xFF1E88E5) : Colors.grey.shade200),
                          ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isBerlangsung ? const Color(0xFFE3F2FD) : isDijadwalkan ? const Color(0xFFFFF3E0) : const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isBerlangsung ? const Color(0xFF1E88E5) : isDijadwalkan ? Colors.orange.shade800 : const Color(0xFF2E7D32),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${task['code']} - ${task['nama']}',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    task['alamat'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.inventory_2_outlined, size: 10, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          '${task['items']}  •  ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 9, color: Colors.black54, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const Icon(Icons.scale_outlined, size: 10, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(
                                        task['berat'],
                                        style: const TextStyle(fontSize: 9, color: Colors.black54, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isBerlangsung)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(6)),
                                child: const Text('Berlangsung', style: TextStyle(fontSize: 9, color: Color(0xFF1E88E5), fontWeight: FontWeight.bold)),
                              )
                            else if (isDijadwalkan)
                              ElevatedButton(
                                onPressed: () => _startTask(task['id']),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Mulai', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(6)),
                                child: Text('Dijadwalkan', style: TextStyle(fontSize: 9, color: Colors.orange.shade800, fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                        ),
                      );
                    }),
                    
                    const SizedBox(height: 24),

                    // Section Selesai
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Selesai',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        Text(
                          'Sembunyikan',
                          style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_completedTasks.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        alignment: Alignment.center,
                        child: const Text('Belum ada tugas selesai.', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.6,
                        ),
                        itemCount: _completedTasks.length,
                        itemBuilder: (context, index) {
                          final task = _completedTasks[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '✓ #${task['code']}',
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                                    ),
                                    Text(
                                      task['waktu'],
                                      style: const TextStyle(fontSize: 9, color: Colors.black54, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${task['berat']} - ${task['kategori']}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ],
                            ),
                          );
                        },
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
          currentIndex: 1,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          onTap: (index) {
            if (index == 0) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => LandingPetugasScreen(token: widget.token, userId: widget.userId),
                ),
                (route) => false,
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RiwayatPetugasScreen(token: widget.token, userId: widget.userId)),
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

  Widget _buildFilterPill(String text, bool isActive, {int? count, Color? color}) {
    final activeColor = color ?? const Color(0xFF2E7D32);
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? activeColor : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : (color ?? Colors.grey),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white.withValues(alpha: 0.3) : (color ?? const Color(0xFF2E7D32)).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : (color ?? const Color(0xFF2E7D32)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
