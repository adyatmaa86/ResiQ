import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../config/session.dart';
import 'landing_petugas.dart';
import 'tugas_petugas.dart';

class RiwayatPetugasScreen extends StatefulWidget {
  final String token;
  final int userId;
  const RiwayatPetugasScreen({
    super.key,
    required this.token,
    required this.userId,
  });

  @override
  State<RiwayatPetugasScreen> createState() => _RiwayatPetugasScreenState();
}

class _RiwayatPetugasScreenState extends State<RiwayatPetugasScreen> {
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedPeriod = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _historyItems = [];

  int _totalPenjemputan = 0;
  int _totalSampah = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() => _isLoading = true);
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer ${widget.token}',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final pickups = data['pickups'] as List? ?? [];
          final myHistory = pickups
              .where(
                (p) =>
                    p['petugas_id'] == widget.userId &&
                    (p['status'] == 'selesai' || p['status'] == 'dibatalkan'),
              )
              .toList();

          double totalWeight = 0.0;
          final itemsList = myHistory.map((p) {
            final user = p['user'] ?? {};
            final items = p['items'] as List? ?? [];
            final catNames = items
                .map((i) => (i['category']?['nama_kelas'] ?? '').toString())
                .where((s) => s.isNotEmpty)
                .join(' + ');

            var totalWeightItem = 0.0;
            var totalPoin = 0.0;
            for (final i in items) {
              final berat =
                  double.tryParse(
                    '${i['berat_aktual'] ?? i['berat_estimasi'] ?? 0}',
                  ) ??
                  0;
              final poinPerKg =
                  double.tryParse(
                    '${i['category']?['poin_per_kilogram'] ?? 0}',
                  ) ??
                  0;
              totalWeightItem += berat;
              totalPoin += berat * poinPerKg;
            }
            totalWeight += totalWeightItem;

            final timeStr = p['jadwal'] != null
                ? DateTime.tryParse(p['jadwal'])
                : null;
            final formattedTime = timeStr != null
                ? '${timeStr.hour.toString().padLeft(2, '0')}.${timeStr.minute.toString().padLeft(2, '0')}'
                : '15.00';

            return {
              'code': 'PR${p['id'].toString().padLeft(3, '0')}',
              'nama': user['nama'] ?? 'Pengguna',
              'alamat': p['alamat_teks'] ?? '-',
              'waktu': formattedTime,
              'sampah': '${totalWeightItem.toStringAsFixed(1)} kg',
              'jenis': catNames.isNotEmpty ? catNames : 'Sampah',
              'poin': '+${totalPoin.round()}',
              'status': p['status'] == 'selesai' ? 'SELESAI' : 'DITOLAK',
              'alasan': p['status'] == 'dibatalkan'
                  ? 'Dibatalkan oleh admin/petugas'
                  : '',
            };
          }).toList();

          setState(() {
            _historyItems = itemsList;
            _totalPenjemputan = myHistory.length;
            _totalSampah = totalWeight.round();
            _isLoading = false;
          });
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredItems {
    if (_searchQuery.isEmpty) return _historyItems;
    return _historyItems.where((item) {
      final nameMatches = item['nama'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final codeMatches = item['code'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final addressMatches = item['alamat'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return nameMatches || codeMatches || addressMatches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _fetchHistory,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  children: [
                    const SizedBox(height: 24),

                    // Title
                    const Text(
                      'Riwayat Penjemputan',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola dan selesaikan Penjemputan Sampah',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Search Bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: TextField(
                              controller: _searchController,
                              textAlignVertical: TextAlignVertical.center,
                              style: const TextStyle(fontSize: 13),
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Cari customer atau ID...',
                                hintStyle: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                        child: const Icon(
                                          Icons.clear,
                                          color: Colors.grey,
                                          size: 18,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Icon(
                              Icons.tune,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Stats
                    const Text(
                      'Statistik Riwayat',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(
                                  0xFF2E7D32,
                                ).withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Penjemputan',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$_totalPenjemputan',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(
                                  Icons.local_shipping,
                                  color: Color(0xFF2E7D32),
                                  size: 32,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(
                                  0xFF1E88E5,
                                ).withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Sampah',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$_totalSampah kg',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF1E88E5),
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(
                                  Icons.eco_rounded,
                                  color: Color(0xFF1E88E5),
                                  size: 32,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Filter Pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill('Semua', _selectedPeriod == 'Semua'),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            'Bulan Ini',
                            _selectedPeriod == 'Bulan Ini',
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            'Minggu Ini',
                            _selectedPeriod == 'Minggu Ini',
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            'Hari Ini',
                            _selectedPeriod == 'Hari Ini',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Calendar Tag
                    Row(
                      children: [
                        const Text(
                          '📅 27 Juli 2026 (Hari Ini)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF2E7D32),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${_filteredItems.length}',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // List Cards
                    if (_filteredItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        alignment: Alignment.center,
                        child: const Text(
                          'Tidak ada riwayat penjemputan.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      )
                    else
                      ..._filteredItems.map((item) {
                        final isSelesai = item['status'] == 'SELESAI';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelesai
                                  ? const Color(
                                      0xFF2E7D32,
                                    ).withValues(alpha: 0.15)
                                  : Colors.redAccent.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '#${item['code']} - ${item['nama']}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelesai
                                          ? const Color(0xFFE8F5E9)
                                          : const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item['status'],
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: isSelesai
                                            ? const Color(0xFF2E7D32)
                                            : const Color(0xFFD32F2F),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item['alamat'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _buildHistoryDetailItem(
                                    'Waktu',
                                    item['waktu'],
                                  ),
                                  const Spacer(),
                                  _buildHistoryDetailItem(
                                    'Sampah',
                                    item['sampah'],
                                    valueColor: isSelesai
                                        ? const Color(0xFF2E7D32)
                                        : Colors.black87,
                                  ),
                                  const Spacer(),
                                  if (isSelesai)
                                    _buildHistoryDetailItem(
                                      'Jenis Sampah',
                                      item['jenis'],
                                    )
                                  else
                                    _buildHistoryDetailItem(
                                      'Alasan',
                                      item['alasan'].toString().isNotEmpty
                                          ? item['alasan']
                                          : 'Dibatalkan',
                                      valueColor: const Color(0xFFD32F2F),
                                    ),
                                  const Spacer(),
                                  if (isSelesai)
                                    _buildHistoryDetailItem(
                                      'Poin Didapat',
                                      item['poin'],
                                      valueColor: const Color(0xFF2E7D32),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 100), // Spacing
                  ],
                ),
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 2,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          onTap: (index) {
            if (index == 0) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => LandingPetugasScreen(
                    token: widget.token,
                    userId: widget.userId,
                  ),
                ),
                (route) => false,
              );
            } else if (index == 1) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => TugasPetugasScreen(
                    token: widget.token,
                    userId: widget.userId,
                  ),
                ),
                (route) => false,
              );
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_turned_in),
              label: 'Tugas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(String text, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1E88E5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? const Color(0xFF1E88E5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryDetailItem(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
