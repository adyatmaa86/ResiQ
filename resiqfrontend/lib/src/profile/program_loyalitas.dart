import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';

class ProgramLoyalitasScreen extends StatefulWidget {
  const ProgramLoyalitasScreen({super.key});

  @override
  State<ProgramLoyalitasScreen> createState() => _ProgramLoyalitasScreenState();
}

class _ProgramLoyalitasScreenState extends State<ProgramLoyalitasScreen> {
  int _userPoints = 0;
  bool _isLoading = true;
  String _selectedCategory = 'Semua';
  List<dynamic> _allRewards = [];
  String _token = '';

  @override
  void initState() {
    super.initState();
    _loadPointsAndToken();
  }

  Future<void> _loadPointsAndToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final points = prefs.getInt('user_saldo_poin') ?? 0;
    
    if (mounted) {
      setState(() {
        _token = token;
        _userPoints = points;
      });
    }
    _fetchRewards();
  }

  Future<void> _fetchRewards() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.rewards}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() {
            _allRewards = data['rewards'] as List<dynamic>? ?? [];
            _isLoading = false;
          });
          return;
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _claimReward(int id, String rewardName, int cost) async {
    if (_userPoints < cost) {
      _showCustomAlert(
        context: context,
        title: 'Poin Tidak Cukup',
        message: 'Poin Anda tidak mencukupi untuk ditukarkan dengan $rewardName.',
        isSuccess: false,
      );
      return;
    }

    // Tampilkan konfirmasi klaim
    final confirm = await _showCustomConfirmAlert(
      context: context,
      title: 'Tukarkan Poin?',
      message: 'Apakah Anda yakin ingin menukarkan $cost poin untuk $rewardName?',
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.redemptions}'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'reward_id': id,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        // Kurangi poin secara lokal dan update
        final newPoints = data['poin_sisa'] ?? (_userPoints - cost);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_saldo_poin', newPoints);

        if (mounted) {
          setState(() {
            _userPoints = newPoints;
          });
          _showCustomAlert(
            context: context,
            title: 'Klaim Berhasil!',
            message: 'Selamat! Poin Anda berhasil ditukarkan dengan $rewardName.',
            isSuccess: true,
          );
        }
      } else {
        if (await handleUnauthorized(response.statusCode)) return;
        final errorMsg = data['message'] ?? 'Gagal menukarkan poin. Coba lagi.';
        if (mounted) {
          _showCustomAlert(
            context: context,
            title: 'Gagal',
            message: errorMsg,
            isSuccess: false,
          );
        }
      }
    } catch (_) {
      if (mounted) {
        _showCustomAlert(
          context: context,
          title: 'Error Jaringan',
          message: 'Gagal menghubungi server. Pastikan koneksi Anda lancar.',
          isSuccess: false,
        );
      }
    }

    _fetchRewards();
  }

  List<dynamic> get _filteredRewards {
    if (_selectedCategory == 'Semua') return _allRewards;
    return _allRewards.where((r) =>
        r['kategori']?.toString().toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  String _formatPoin(int poin) {
    final s = poin.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRewards;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Program Loyalitas',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading && _allRewards.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF43A047),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Points Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/card-riwayat-jemput.jpeg'),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [Colors.black.withValues(alpha: 0.6), Colors.black.withValues(alpha: 0.2)],
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.star, color: Colors.yellow, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Poin Kamu',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _formatPoin(_userPoints),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Poin',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Eco Rewards',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4D2E),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Horizontal category filter list
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildPillFilter('Semua'),
                      const SizedBox(width: 8),
                      _buildPillFilter('Sembako'),
                      const SizedBox(width: 8),
                      _buildPillFilter('Voucher'),
                      const SizedBox(width: 8),
                      _buildPillFilter('Perabot'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Rewards list view
                Expanded(
                  child: Container(
                    color: const Color(0xFFF8FAFC),
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada rewards yang tersedia.',
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final reward = filtered[index];
                              final kategori = reward['kategori']?.toString() ?? 'Sembako';

                              // Warna & ikon berdasarkan kategori dari server
                              final Map<String, Map<String, dynamic>> kategoriStyle = {
                                'Sembako': {'color': const Color(0xFF16A34A), 'icon': Icons.rice_bowl_outlined},
                                'Voucher': {'color': const Color(0xFF0088FF), 'icon': Icons.confirmation_number_outlined},
                                'Perabot': {'color': const Color(0xFF7C3AED), 'icon': Icons.kitchen_outlined},
                              };
                              final style = kategoriStyle[kategori] ?? {'color': const Color(0xFF43A047), 'icon': Icons.card_giftcard_outlined};

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                  border: Border.all(color: const Color(0xFFF1F5F9)),
                                ),
                                child: Row(
                                  children: [
                                    // Reward image
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: (style['color'] as Color).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: reward['foto'] != null
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: Image.network(
                                                '${ApiConfig.baseUrl}/storage/${reward['foto']}',
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Icon(
                                                  style['icon'] as IconData,
                                                  color: style['color'] as Color,
                                                  size: 36,
                                                ),
                                              ),
                                            )
                                          : Icon(
                                              style['icon'] as IconData,
                                              color: style['color'] as Color,
                                              size: 36,
                                            ),
                                    ),
                                    const SizedBox(width: 14),

                                    // Mid Column details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  reward['nama'] ?? '-',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black87,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                'Tersedia ${reward['stok'] ?? 0}',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.black45,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            reward['deskripsi'] ?? '-',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black54,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF9C4),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${reward['biaya_poin'] ?? 0} poin',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFF57F17),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Redeem button
                                    GestureDetector(
                                      onTap: () => _claimReward(
                                        reward['id'],
                                        reward['nama'],
                                        reward['biaya_poin'],
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF43A047), Color(0xFF1B5E20)],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF1B5E20).withValues(alpha: 0.25),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Text(
                                          'Tukarkan',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPillFilter(String categoryName) {
    final isSelected = _selectedCategory == categoryName;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = categoryName;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B4D2E) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF1B4D2E) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Text(
          categoryName,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // --- Premium Alert UI yang setara SweetAlert ---
  void _showCustomAlert({
    required BuildContext context,
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: isSuccess ? const Color(0xFFE8F5E9) : const Color(0xFFFFE5E5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                  color: isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F),
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showCustomConfirmAlert({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0F7FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.help_outline_outlined,
                  color: Color(0xFF00ACC1),
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Batal', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Ya', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
