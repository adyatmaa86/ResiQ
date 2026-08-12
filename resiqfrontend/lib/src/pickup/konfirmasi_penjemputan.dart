import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';
import 'penjemputan_sampah.dart';
import 'tracking_penjemputan.dart';

class KonfirmasiPenjemputanScreen extends StatefulWidget {
  final String address;
  final double latitude;
  final double longitude;
  final DateTime jadwal;
  final Map<String, int> quantities;
  final Map<String, int> categoryMap;

  const KonfirmasiPenjemputanScreen({
    super.key,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.jadwal,
    required this.quantities,
    required this.categoryMap,
  });

  @override
  State<KonfirmasiPenjemputanScreen> createState() =>
      _KonfirmasiPenjemputanScreenState();
}

class _KonfirmasiPenjemputanScreenState
    extends State<KonfirmasiPenjemputanScreen> {
  bool _isSubmitting = false;

  // ── Helpers ────────────────────────────────────────────────────────────────

  List<MapEntry<WasteItem, int>> _getSelected(List<WasteItem> items) {
    return items
        .where((item) => (widget.quantities[item.name] ?? 0) > 0)
        .map((item) => MapEntry(item, widget.quantities[item.name]!))
        .toList();
  }

  int get _totalWeight => widget.quantities.values.fold(0, (s, q) => s + q);
  int get _totalPoints {
    num points = 0;
    for (final item in [...bernilaiItems, ...takBernilaiItems]) {
      points += ((widget.quantities[item.name] ?? 0) * item.pricePerKg);
    }
    return points.toInt();
  }

  String _formatPoints(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${buf.toString()} Poin';
  }

  // ── API Submit ─────────────────────────────────────────────────────────────

  Future<void> _submitPickup() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        _showMsg('Token tidak ditemukan', isError: true);
        return;
      }

      final items = <Map<String, dynamic>>[];
      final namesWithoutId = <String>[];
      widget.quantities.forEach((name, qty) {
        if (qty > 0) {
          final categoryId = widget.categoryMap[name];
          if (categoryId != null) {
            items.add({'category_id': categoryId, 'berat_estimasi': qty});
          } else {
            namesWithoutId.add(name);
          }
        }
      });

      if (namesWithoutId.isNotEmpty) {
        _showMsg(
          'Kategori "${namesWithoutId.join(', ')}" belum tersedia. Silakan kembali dan coba lagi.',
          isError: true,
        );
        return;
      }

      if (items.isEmpty) {
        _showMsg('Tidak ada sampah yang dipilih', isError: true);
        return;
      }

      final body = jsonEncode({
        'latitude': widget.latitude,
        'longitude': widget.longitude,
        'alamat_teks': widget.address,
        'jadwal': widget.jadwal.toIso8601String(),
        'items': items,
      });

      debugPrint('Submitting pickup: $body');

      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.pickupRequests}'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('Pickup response: ${response.statusCode} ${response.body}');

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        _showMsg('Penjemputan berhasil dibuat!');
        final pickup = data['pickup'];
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TrackingPenjemputanScreen(
              address: widget.address,
              quantities: widget.quantities,
              totalIncome: _totalPoints,
              pickupId: pickup?['id'],
            ),
          ),
        );
      } else {
        if (await handleUnauthorized(response.statusCode)) return;
        _showMsg(data['message'] ?? 'Gagal membuat penjemputan', isError: true);
      }
    } catch (e) {
      debugPrint('Error submitting pickup: $e');
      if (!mounted) return;
      _showMsg('Error: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMsg(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final selectedBernilai = _getSelected(bernilaiItems);
    final selectedTakBernilai = _getSelected(takBernilaiItems);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.black87),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Penjemputan Sampah',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                children: [
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alamat Penjemputan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.home_outlined,
                                color: Color(0xFF43A047),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.address,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF43A047),
                                side: const BorderSide(
                                  color: Color(0xFF43A047),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Ubah Alamat',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Color(0xFF43A047),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatJadwal(widget.jadwal),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Sampah',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        if (selectedBernilai.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          const Text(
                            'Sampah Bernilai',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF43A047),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...selectedBernilai.map(
                            (e) => _WasteDetailRow(item: e.key, qty: e.value),
                          ),
                        ],
                        if (selectedTakBernilai.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          const Text(
                            'Sampah Tak Bernilai',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...selectedTakBernilai.map(
                            (e) => _WasteDetailRow(item: e.key, qty: e.value),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi Berat',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '$_totalWeight Kg',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        const Text(
                          'Perkiraan Poin',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi Poin',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              _formatPoints(_totalPoints),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.amber.shade400,
                              width: 0.5,
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.payments_outlined,
                                color: Color(0xFFF57F17),
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Biaya jasa penjemputan dihitung otomatis dari jarak petugas ke lokasi Anda dan dibayar langsung ke petugas (tunai). Poin Anda tidak dipotong.',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: const Color(0xFFF5F5F5),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitPickup,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade400,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Cari Penjemput',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }

  String _formatJadwal(DateTime dt) {
    final bulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _WasteDetailRow extends StatelessWidget {
  final WasteItem item;
  final int qty;
  const _WasteDetailRow({required this.item, required this.qty});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, color: item.iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  item.category,
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          Text(
            '$qty Kg',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
