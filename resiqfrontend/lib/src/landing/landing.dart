import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';
import '../auth/login_screen.dart';
import '../detection/menu_deteksi.dart';
import '../pickup/alamat_penjemputan.dart';
import '../profile/profile_screen.dart';
import '../pickup/tracking_penjemputan.dart';
import '../detection/scanner_page.dart';
import '../ai/resiq_ai_screen.dart';
import '../profile/program_loyalitas.dart';

class LandingScreen extends StatefulWidget {
  final String? token;
  final int? userId;
  const LandingScreen({super.key, this.token, this.userId});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  String? _token;
  int _currentIndex = 0;

  String _userName = 'Pengguna';
  String _userAddress = '-';
  int _saldoPoin = 0;
  Map<String, dynamic>? _activePickup;
  List<Map<String, dynamic>> _educationContents = [];

  @override
  void initState() {
    super.initState();
    _token = widget.token;
    if (_token == null) {
      _loadToken();
    } else {
      _fetchDashboard();
    }
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token != null) {
      _fetchDashboard();
    }
  }

  Future<void> _fetchDashboard() async {
    if (_token == null) return;

    try {
      final profileRes = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.userProfile}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 5));

      if (profileRes.statusCode == 200) {
        final profileData = jsonDecode(profileRes.body);
        if (profileData['success'] == true) {
          final user = profileData['user'];
          setState(() {
            _userName = user['nama'] ?? 'Pengguna';
            _userAddress = user['alamat'] ?? '-';
            _saldoPoin = user['saldo_poin'] ?? 0;
          });
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_nama', _userName);
          await prefs.setString('user_alamat', _userAddress);
          await prefs.setInt('user_saldo_poin', _saldoPoin);
        }
      }
      if (await handleUnauthorized(profileRes.statusCode)) return;
    } catch (_) {}

    try {
      final pickupRes = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 5));

      if (pickupRes.statusCode == 200) {
        final pickupData = jsonDecode(pickupRes.body);
        if (pickupData['success'] == true) {
          final pickups = pickupData['pickups'] as List;
          final active = pickups.where((p) =>
              p['status'] == 'menunggu' || p['status'] == 'diterima' || p['status'] == 'dijemput').toList();
          setState(() {
            if (active.isNotEmpty) {
              _activePickup = active.first;
            } else {
              _activePickup = null;
            }
          });
        }
      }
      if (await handleUnauthorized(pickupRes.statusCode)) return;
    } catch (_) {}

    try {
      final eduRes = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.educationContents}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 5));

      if (eduRes.statusCode == 200) {
        final eduData = jsonDecode(eduRes.body);
        if (eduData['success'] == true) {
          setState(() {
            _educationContents = List<Map<String, dynamic>>.from(eduData['contents'] ?? []);
          });
        }
      }
      if (await handleUnauthorized(eduRes.statusCode)) return;
    } catch (_) {}
  }

  Future<void> _handleLogout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.logout}'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
        ).timeout(const Duration(seconds: 3));
      } catch (_) {}
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: _currentIndex == 0 ? _buildHomeBody() : ProfileScreen(onLogout: _handleLogout),
      ),

      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      _currentIndex = 0;
                    });
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.home,
                        color: _currentIndex == 0 ? const Color(0xFF4CAF50) : Colors.blueGrey,
                        size: 26,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Beranda',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _currentIndex == 0 ? const Color(0xFF4CAF50) : Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
                InkWell(
                  onTap: () {
                    setState(() {
                      _currentIndex = 1;
                    });
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person,
                        color: _currentIndex == 1 ? const Color(0xFF4CAF50) : Colors.blueGrey,
                        size: 26,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _currentIndex == 1 ? const Color(0xFF4CAF50) : Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -24,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ScannerScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB2FF00), Color(0xFF4CAF50)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/scan.png',
                        width: 28,
                        height: 28,
                        color: Colors.white,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Scan',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    final poinFormatted = _saldoPoin.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return RefreshIndicator(
      onRefresh: _fetchDashboard,
      color: const Color(0xFF43A047),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // 1. Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Row(
              children: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'logout') {
                      _handleLogout();
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Keluar Akun', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo-avatar.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.person,
                          color: Color(0xFF1B4D2E),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 12, color: Color(0xFF4CAF50)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _userAddress,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.blueGrey, size: 22),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_outlined, color: Colors.blueGrey, size: 22),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 2. Total Nilai Sampah Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage('assets/images/background-kotak.jpeg'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Nilai Sampah',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$poinFormatted Poin',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF2E7D32),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            minimumSize: const Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text(
                            'Kelola',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 3. Berita & Edukasi Section
          _buildBeritaEdukasi(),

          const SizedBox(height: 24),

          // 4. Section Aksi Cepat
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Aksi Cepat',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4D2E),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Grid 6 Tombol Aksi Cepat
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                _buildAksiCard(
                  'RESIQ AI',
                  'assets/images/resiq-ai.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ResiqAiScreen(),
                      ),
                    );
                  },
                ),
                _buildAksiCard(
                  'Deteksi\nSampah',
                  'assets/images/deteksi-sampah.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MenuDeteksiScreen(),
                      ),
                    );
                  },
                ),
                _buildAksiCard(
                  'Penjemputan\nSampah',
                  'assets/images/penjemputan-barang.png',
                  onTap: () {
                    if (_activePickup != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Anda memiliki penjemputan aktif yang sedang berlangsung. Silakan selesaikan atau batalkan terlebih dahulu.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AlamatPenjemputanScreen(),
                      ),
                    );
                  },
                ),
                _buildAksiCard('Permainan', 'assets/images/permainan.png', isComingSoon: true),
                _buildAksiCard(
                  'Program\nLoyalitas',
                  'assets/images/program-loyalitas.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProgramLoyalitasScreen(),
                      ),
                    );
                  },
                ),
                _buildAksiCard('Prediksi\nSampah', 'assets/images/prediksi-sampah.png', isComingSoon: true),
              ],
            ),
          ),

          // Penjemputan Sedang Berlangsung Card
          if (_activePickup != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: const Border(
                    left: BorderSide(color: Color(0xFF3E6B27), width: 6),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/jam-pasir-landing.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.hourglass_empty,
                            color: Color(0xFF3E6B27),
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Penjemputan Sedang Berlangsung',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B4D2E),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${_activePickup!['status']}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                     ElevatedButton(
                      onPressed: () {
                        // Gather details from active pickup
                        final itemsList = _activePickup!['items'] as List? ?? [];
                        final Map<String, int> qtyMap = {};
                        int totalEstIncome = 0;
                        for (final item in itemsList) {
                          final cat = item['category'] ?? {};
                          final name = cat['nama_kelas'] ?? 'Sampah';
                          final est = (double.tryParse('${item['berat_estimasi'] ?? 0}') ?? 0.0).toInt();
                          qtyMap[name] = est;
                          final price = cat['poin_per_kilogram'] ?? 0;
                          totalEstIncome += est * (price as int);
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TrackingPenjemputanScreen(
                              address: _activePickup!['alamat_teks'] ?? '',
                              quantities: qtyMap,
                              totalIncome: totalEstIncome,
                              pickupId: _activePickup!['id'],
                              latitude: double.tryParse(
                                  '${_activePickup!['latitude'] ?? ''}'),
                              longitude: double.tryParse(
                                  '${_activePickup!['longitude'] ?? ''}'),
                            ),
                          ),
                        ).then((_) {
                          _fetchDashboard();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3E6B27),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: const Text(
                        'Lihat Status Detail →',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildBeritaEdukasi() {
    final tabs = ['Edukasi', 'Teknologi', 'Lingkungan'];

    return StatefulBuilder(
      builder: (context, setLocalState) {
        int selectedTab = 0;

        return StatefulBuilder(
          builder: (context, setTabState) {
            final filtered = _educationContents.where((c) {
              final kategori = (c['kategori'] ?? '').toString().toLowerCase();
              final tab = tabs[selectedTab].toLowerCase();
              return kategori == tab;
            }).toList();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Berita & Edukasi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B4D2E),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(fontSize: 12, color: Color(0xFF43A047), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(tabs.length, (i) {
                      final isSelected = i == selectedTab;
                      return GestureDetector(
                        onTap: () => setTabState(() => selectedTab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF2E7D32) : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(
                            tabs[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black54,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                            child: Image.asset(
                              'assets/images/foto-deteksi-sampah.png',
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 140,
                                color: const Color(0xFFE8F5E9),
                                child: const Center(
                                  child: Icon(Icons.image, size: 50, color: Color(0xFF43A047)),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    filtered[0]['judul'] ?? '-',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Baca Selengkapnya →',
                                    style: TextStyle(fontSize: 10, color: Color(0xFF43A047), fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Text(
                          'Belum ada konten edukasi',
                          style: TextStyle(fontSize: 12, color: Colors.black45),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAksiCard(String label, String imageAsset, {VoidCallback? onTap, bool isComingSoon = false}) {
    return GestureDetector(
      onTap: isComingSoon ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isComingSoon ? 0.55 : 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    imageAsset,
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.widgets_outlined,
                      size: 32,
                      color: Color(0xFF1B4D2E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            if (isComingSoon)
              Transform.rotate(
                angle: -0.35,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE05600),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'COMING SOON',
                    style: TextStyle(
                      fontSize: 6.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
