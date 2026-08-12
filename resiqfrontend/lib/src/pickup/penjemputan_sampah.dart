import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../config/session.dart';
import 'konfirmasi_penjemputan.dart';

class WasteItem {
  final int? id;
  final String name;
  final String displayName;
  final String category;
  final String subtitle;
  final String priceLabel;
  final int pricePerKg;
  final bool isBernilai;
  final IconData icon;
  final Color iconColor;

  const WasteItem({
    this.id,
    required this.name,
    required this.displayName,
    required this.category,
    required this.subtitle,
    required this.priceLabel,
    required this.pricePerKg,
    required this.isBernilai,
    required this.icon,
    required this.iconColor,
  });

  factory WasteItem.fromApi(Map<String, dynamic> cat) {
    final poinPerKg = cat['poin_per_kilogram'] ?? 0;
    final isBernilai = poinPerKg > 0;
    final nama = cat['nama_kelas'] ?? 'Tidak Diketahui';
    final deskripsi = cat['deskripsi'] ?? '';
    final namaLower = nama.toLowerCase();

    final IconData icon;
    final Color iconColor;
    final String categoryLabel;

    if (namaLower.contains('organik') && !namaLower.contains('anorganik')) {
      icon = Icons.eco_outlined;
      iconColor = const Color(0xFF66BB6A);
      categoryLabel = 'Bahan organik';
    } else if (namaLower.contains('b3') || namaLower.contains('bahaya')) {
      icon = Icons.dangerous_outlined;
      iconColor = const Color(0xFFFF7043);
      categoryLabel = 'Berbahaya & beracun';
    } else {
      icon = Icons.recycling;
      iconColor = const Color(0xFF42A5F5);
      categoryLabel = 'Daur ulang';
    }

    String subtitle;
    if (isBernilai) {
      subtitle = '$poinPerKg Poin/kg';
    } else {
      subtitle = deskripsi.isNotEmpty ? deskripsi : '-';
    }

    return WasteItem(
      id: cat['id'],
      name: nama,
      displayName: nama,
      category: categoryLabel,
      subtitle: subtitle,
      priceLabel: isBernilai ? '$poinPerKg Poin/kg' : '0 Poin',
      pricePerKg: poinPerKg,
      isBernilai: isBernilai,
      icon: icon,
      iconColor: iconColor,
    );
  }
}

const List<WasteItem> bernilaiItems = [
  WasteItem(
    name: 'Anorganik',
    displayName: 'Anorganik',
    category: 'Daur ulang',
    subtitle: '200 Poin/kg',
    priceLabel: '200 Poin/kg',
    pricePerKg: 200,
    isBernilai: true,
    icon: Icons.recycling,
    iconColor: Color(0xFF42A5F5),
  ),
];

const List<WasteItem> takBernilaiItems = [
  WasteItem(
    name: 'Organik',
    displayName: 'Organik',
    category: 'Bahan organik',
    subtitle: 'Dapat dijadikan kompos',
    priceLabel: '0 Poin',
    pricePerKg: 0,
    isBernilai: false,
    icon: Icons.eco_outlined,
    iconColor: Color(0xFF66BB6A),
  ),
  WasteItem(
    name: 'B3',
    displayName: 'B3',
    category: 'Berbahaya & beracun',
    subtitle: 'Limbah berbahaya & beracun',
    priceLabel: '0 Poin',
    pricePerKg: 0,
    isBernilai: false,
    icon: Icons.dangerous_outlined,
    iconColor: Color(0xFFFF7043),
  ),
];

class PenjemputanSampahScreen extends StatefulWidget {
  final String address;
  final double latitude;
  final double longitude;
  final DateTime jadwal;

  PenjemputanSampahScreen({
    super.key,
    this.address = 'Alamat belum ditentukan',
    this.latitude = -6.2088,
    this.longitude = 106.8456,
    DateTime? jadwal,
  }) : jadwal = jadwal ?? DateTime.now().add(const Duration(days: 1));

  @override
  State<PenjemputanSampahScreen> createState() =>
      _PenjemputanSampahScreenState();
}

class _PenjemputanSampahScreenState extends State<PenjemputanSampahScreen> {
  final Map<String, int> _quantities = {};
  List<WasteItem> _bernilaiItems = [];
  List<WasteItem> _takBernilaiItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final headers = {'Accept': 'application/json'};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.wasteCategories}'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final categories = data['categories'] as List;
          final items = categories.map((c) => WasteItem.fromApi(c)).toList();
          setState(() {
            _bernilaiItems = items.where((i) => i.isBernilai).toList();
            _takBernilaiItems = items.where((i) => !i.isBernilai).toList();
            _isLoading = false;
          });
          return;
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
      _useFallbackItems();
    } catch (_) {
      _useFallbackItems();
    }
  }

  void _useFallbackItems() {
    setState(() {
      _bernilaiItems = bernilaiItems;
      _takBernilaiItems = takBernilaiItems;
      _isLoading = false;
    });
  }

  int get _totalItems => _quantities.values.where((q) => q > 0).length;
  int get _totalWeight => _quantities.values.fold(0, (s, q) => s + q);
  int get _totalIncome {
    int income = 0;
    for (final item in [..._bernilaiItems, ..._takBernilaiItems]) {
      income += ((_quantities[item.name] ?? 0) * item.pricePerKg);
    }
    return income;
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

  void _showAddSheet(WasteItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddWeightSheet(
        item: item,
        initialQty: _quantities[item.name] ?? 0,
        onConfirm: (qty) => setState(() => _quantities[item.name] = qty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sampah Apa yang Akan Dijemput\nHari Ini?',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Pilih jenis sampah yang sudah\nkamu siapkan di rumah',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Image.asset(
                                'assets/images/ndas-penjemputan.png',
                                width: 70,
                                height: 70,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Color(0xFF66BB6A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        _SectionHeader(
                          icon: Icons.recycling,
                          iconColor: const Color(0xFF43A047),
                          label: 'Sampah Bernilai',
                          sublabel: '(Dapat Di Jual)',
                        ),
                        const SizedBox(height: 10),
                        ..._bernilaiItems.map(
                          (item) => _WasteListTile(
                            item: item,
                            qty: _quantities[item.name] ?? 0,
                            onTambah: () => _showAddSheet(item),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _SectionHeader(
                          icon: Icons.delete_outline,
                          iconColor: Colors.redAccent,
                          label: 'Sampah Tak Bernilai',
                          sublabel: '',
                        ),
                        const SizedBox(height: 10),
                        ..._takBernilaiItems.map(
                          (item) => _WasteListTile(
                            item: item,
                            qty: _quantities[item.name] ?? 0,
                            onTambah: () => _showAddSheet(item),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomSheet: _totalWeight > 0
          ? Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 14,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jenis Sampah: $_totalItems',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 20,
                        color: Colors.grey.shade300,
                      ),
                      Text(
                        'Total Berat: $_totalWeight kg',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estimasi Poin yang Didapat:',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        Text(
                          _formatPoints(_totalIncome),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Minimum berat penjemputan 3 kg',
                          style: TextStyle(fontSize: 11, color: Colors.orange),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _totalWeight >= 3
                            ? () {
                                final allItems = [
                                  ..._bernilaiItems,
                                  ..._takBernilaiItems,
                                ];
                                final selected = allItems
                                    .where(
                                      (i) => (_quantities[i.name] ?? 0) > 0,
                                    )
                                    .toList();
                                if (selected.any((i) => i.id == null)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kategori sampah belum tersedia. Muat ulang halaman lalu coba lagi.',
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                  return;
                                }
                                final catMap = <String, int>{};
                                for (final item in selected) {
                                  catMap[item.name] = item.id!;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => KonfirmasiPenjemputanScreen(
                                      address: widget.address,
                                      latitude: widget.latitude,
                                      longitude: widget.longitude,
                                      jadwal: widget.jadwal,
                                      quantities: Map.from(_quantities),
                                      categoryMap: catMap,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF43A047),
                          disabledBackgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Lanjut',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String sublabel;

  const _SectionHeader({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        if (sublabel.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(
            sublabel,
            style: const TextStyle(fontSize: 12, color: Colors.black45),
          ),
        ],
      ],
    );
  }
}

class _WasteListTile extends StatelessWidget {
  final WasteItem item;
  final int qty;
  final VoidCallback onTambah;

  const _WasteListTile({
    required this.item,
    required this.qty,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          if (qty > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$qty kg',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          ElevatedButton(
            onPressed: onTambah,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Tambah',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddWeightSheet extends StatefulWidget {
  final WasteItem item;
  final int initialQty;
  final ValueChanged<int> onConfirm;

  const _AddWeightSheet({
    required this.item,
    required this.initialQty,
    required this.onConfirm,
  });

  @override
  State<_AddWeightSheet> createState() => _AddWeightSheetState();
}

class _AddWeightSheetState extends State<_AddWeightSheet> {
  late int _qty;

  @override
  void initState() {
    super.initState();
    _qty = widget.initialQty == 0 ? 1 : widget.initialQty;
  }

  int get _estimatedIncome => _qty * widget.item.pricePerKg;

  String _formatPoints(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${buf.toString()} Poin';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: widget.item.iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.item.icon,
                  color: widget.item.iconColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Poin: ${widget.item.priceLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SmallCircleBtn(
                    icon: Icons.remove,
                    onTap: () {
                      if (_qty > 1) setState(() => _qty--);
                    },
                    active: _qty > 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        Text(
                          '$_qty',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        const Text(
                          'kg',
                          style: TextStyle(fontSize: 11, color: Colors.black45),
                        ),
                      ],
                    ),
                  ),
                  _SmallCircleBtn(
                    icon: Icons.add,
                    onTap: () => setState(() => _qty++),
                    active: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (widget.item.isBernilai && _estimatedIncome > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Estimasi Poin:',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  Text(
                    _formatPoints(_estimatedIncome),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onConfirm(_qty);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                'Lanjut',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  const _SmallCircleBtn({
    required this.icon,
    required this.onTap,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF43A047) : Colors.grey.shade200,
          shape: BoxShape.circle,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF43A047).withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Icon(icon, color: active ? Colors.white : Colors.grey, size: 18),
      ),
    );
  }
}
