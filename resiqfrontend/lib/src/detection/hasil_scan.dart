import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';
import 'kategori_helper.dart';
import 'scanner_page.dart';

class HasilScanScreen extends StatefulWidget {
  final String predictedLabel;
  final double confidence;
  final String imagePath;

  const HasilScanScreen({
    super.key,
    required this.predictedLabel,
    required this.confidence,
    required this.imagePath,
  });

  @override
  State<HasilScanScreen> createState() => _HasilScanScreenState();
}

class _HasilScanScreenState extends State<HasilScanScreen> {
  bool _isSaving = false;
  bool _isSaved = false;

  static Map<String, int>? _kategoriIdCache;

  Future<int?> _resolveCategoryId(String kategori) async {
    final cached = _kategoriIdCache;
    if (cached != null) return cached[kategori.toLowerCase()];

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return null;

    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.wasteCategories}'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      if (await handleUnauthorized(response.statusCode)) return null;
      return null;
    }

    final data = jsonDecode(response.body);
    final raws = data['categories'] ?? data['waste_categories'] ?? data['data'];
    if (raws is! List) return null;

    final map = <String, int>{};
    for (final c in raws) {
      final nama = (c['nama_kelas'] ?? '').toString();
      if (nama.isNotEmpty && c['id'] is num) {
        map[nama.toLowerCase()] = (c['id'] as num).toInt();
      }
    }
    if (map.isEmpty) return null;

    _kategoriIdCache = map;
    return map[kategori.toLowerCase()];
  }

  Future<void> _saveScan() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        _showMessage(
          'Token tidak ditemukan, silakan login ulang.',
          isError: true,
        );
        return;
      }

      final kategori = mapDeteksiLabelKeKategori(widget.predictedLabel);
      final categoryId = await _resolveCategoryId(kategori);
      if (categoryId == null) {
        _showMessage(
          'Kategori sampah tidak dapat dimuat. Periksa koneksi lalu coba lagi.',
          isError: true,
        );
        return;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.scans}');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['category_id'] = categoryId.toString();
      request.fields['skor_keyakinan'] = widget.confidence.toStringAsFixed(6);

      // Upload gambar jika path tersedia dan file ada
      if (widget.imagePath.isNotEmpty) {
        final imageFile = File(widget.imagePath);
        if (await imageFile.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath('url_citra', widget.imagePath),
          );
        }
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 20),
      );
      final responseBody = await streamedResponse.stream.bytesToString();
      final data = jsonDecode(responseBody);

      if (streamedResponse.statusCode == 201 && data['success'] == true) {
        setState(() => _isSaved = true);
        _showMessage(
          'Scan berhasil disimpan! Poin diberikan setelah penjemputan selesai.',
        );
      } else {
        if (await handleUnauthorized(streamedResponse.statusCode)) return;
        _showMessage(data['message'] ?? 'Gagal menyimpan.', isError: true);
      }
    } catch (e) {
      _showMessage('Gagal terhubung ke server.', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // Dynamic content mapping based on the classification label
  Map<String, dynamic> _getRecommendationDetails(String label) {
    switch (label.toLowerCase()) {
      case 'anorganik':
        return {
          'name': 'Sampah Anorganik',
          'kondisi': 'Tidak Mudah Terurai',
          'tips': [
            'Pisahkan sampah anorganik (plastik, kaleng, kaca, kertas) sebelum dibuang.',
            'Cuci dan keringkan kemasan plastik atau kaleng sebelum dikumpulkan.',
            'Serahkan ke bank sampah atau petugas ResiQ untuk didaur ulang.',
          ],
          'warning':
              'Sampah anorganik membutuhkan ratusan tahun untuk terurai. Jangan dibakar sembarangan karena menghasilkan gas beracun.',
        };
      case 'organik':
        return {
          'name': 'Sampah Organik',
          'kondisi': 'Mudah Terurai (Basah)',
          'tips': [
            'Pisahkan sampah organik dari sampah anorganik sejak awal.',
            'Gunakan sebagai bahan kompos untuk pupuk tanaman.',
            'Simpan dalam wadah tertutup agar tidak menimbulkan bau menyengat.',
          ],
          'warning':
              'Jangan mencampurkan plastik atau bahan kimia ke dalam timbunan sampah organik karena akan merusak kualitas kompos.',
        };
      case 'b3':
        return {
          'name': 'Limbah B3 (Berbahaya & Beracun)',
          'kondisi': 'Sangat Berbahaya',
          'tips': [
            'Simpan dalam wadah khusus yang tertutup rapat dan berlabel B3.',
            'Jangan mencampur dengan sampah rumah tangga biasa.',
            'Serahkan ke drop point limbah B3 atau fasilitas pengolahan khusus.',
          ],
          'warning':
              '⚠️ Limbah B3 mengandung zat beracun yang berbahaya bagi manusia dan lingkungan. Jangan dibuang ke selokan, sungai, atau tempat sampah umum!',
        };
      default:
        return {
          'name': label.toUpperCase(),
          'kondisi': 'Tidak Diketahui',
          'tips': [
            'Identifikasi bahan dasar utama penyusun objek.',
            'Bersihkan objek dari zat cair atau noda lengket.',
            'Tanyakan pada bank sampah terdekat untuk panduan daur ulang spesifik.',
          ],
          'warning':
              'Gunakan wadah pembuangan yang tepat sesuai dengan kategori material objek.',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final kategori = mapDeteksiLabelKeKategori(widget.predictedLabel);
    final details = _getRecommendationDetails(kategori);
    final accuracyPercent = (widget.confidence * 100).toStringAsFixed(1);
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Captured Image background (top 45%)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.45,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.file(File(widget.imagePath), fit: BoxFit.cover),
                ),
                // Safe area gradient overlay at the top for back button readability
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),

          // 3. Bottom Sheet Content Card (scrollable)
          Positioned.fill(
            top: screenHeight * 0.4,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Grey drag handle indicator
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Section: Mascot & Scan Result Summary Box
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Mascot Image
                              Image.asset(
                                'assets/images/hasil-scan-orang.png',
                                width: 100,
                                height: 110,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 100,
                                      height: 110,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.green,
                                      ),
                                    ),
                              ),
                              const SizedBox(width: 12),

                              // Detection result banner (Green box)
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Hasil Scan',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            const Text(
                                              'Jenis Sampah :',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.eco_outlined,
                                                  size: 14,
                                                  color: Colors.orange,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    details['name'],
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1B4D2E),
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            const Text(
                                              'Kondisi :',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.warning_amber_rounded,
                                                  size: 14,
                                                  color: Colors.redAccent,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    '${details['kondisi']} ($accuracyPercent%)',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.redAccent,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Mini Thumbnail preview of scanned image
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.file(
                                          File(widget.imagePath),
                                          width: 46,
                                          height: 46,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Recommendations Box
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FBE7),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(
                                      Icons.check_circle,
                                      color: Color(0xFF1B4D2E),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Rekomendasi Daur ulang :',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1B4D2E),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ...((details['tips'] as List<String>).map((
                                  tip,
                                ) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(top: 6),
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF81C784),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            tip,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF2E7D32),
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList()),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Warning Box
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFDE7),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(
                                      Icons.warning,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Peringatan !',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  details['warning'],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Simpan Hasil Scan Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isSaving || _isSaved
                                  ? null
                                  : _saveScan,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      _isSaved
                                          ? Icons.check_circle
                                          : Icons.save,
                                      size: 20,
                                    ),
                              label: Text(
                                _isSaved
                                    ? 'Tersimpan'
                                    : _isSaving
                                    ? 'Menyimpan...'
                                    : 'Simpan Hasil Scan',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isSaved
                                    ? Colors.grey
                                    : const Color(0xFF43A047),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Bottom buttons row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // "Pelajari..." Button
                              ElevatedButton(
                                onPressed: () {
                                  // Education page action
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFE082),
                                  foregroundColor: const Color(0xFF5D4037),
                                  elevation: 2,
                                  shadowColor: Colors.black12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                child: const Text(
                                  'Pelajari...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              // "Scan Lagi" Button
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF7CB342),
                                      Color(0xFF558B2F),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF558B2F,
                                      ).withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Navigate back to scanner screen
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const ScannerScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    shadowColor: Colors.transparent,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: const Text(
                                    'Scan Lagi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
