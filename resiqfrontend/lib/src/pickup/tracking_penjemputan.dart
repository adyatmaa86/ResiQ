import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../config/config.dart';
import '../config/session.dart';
import '../landing/landing.dart';
import '../petugas/landing_petugas.dart';
import 'penjemputan_sampah.dart';

class TrackingPenjemputanScreen extends StatefulWidget {
  final String address;
  final Map<String, int> quantities;
  final int totalIncome;
  final int? pickupId;
  final double? latitude;
  final double? longitude;

  const TrackingPenjemputanScreen({
    super.key,
    required this.address,
    required this.quantities,
    required this.totalIncome,
    this.pickupId,
    this.latitude,
    this.longitude,
  });

  @override
  State<TrackingPenjemputanScreen> createState() =>
      _TrackingPenjemputanScreenState();
}

class _TrackingPenjemputanScreenState extends State<TrackingPenjemputanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnim;

  String _petugasName = 'Menunggu petugas...';
  String _bankSampah = '-';
  String _status = 'menunggu';
  String _jadwalText = '-';
  String _createdText = '-';
  String _itemsSummary = '-';
  bool _isSelfCancelled = false; // flag: cancelled by user (not admin)
  double? _latitude;
  double? _longitude;
  double? _petugasLatitude;
  double? _petugasLongitude;
  double? _lastPetugasLat;
  double? _lastPetugasLng;
  double? _petugasJarakKm;
  List<LatLng> _routePoints = [];
  Timer? _statusTimer;
  int _biayaJasa = 0;

  @override
  void initState() {
    super.initState();
    _latitude = widget.latitude;
    _longitude = widget.longitude;
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _progressAnim = Tween(begin: 0.0, end: 0.65).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
    );
    _progressController.forward();
    _fetchPickupData();
    _startPolling();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  void _startPolling() {
    if (widget.pickupId == null) return;
    _statusTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchPickupData(fromPolling: true);
    });
  }

  void _stopPolling() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  Future<void> _fetchPickupData({bool fromPolling = false}) async {
    if (widget.pickupId == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return;

      final response = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}',
            ),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          final pickup = data['pickup'];
          final petugas = pickup['petugas'];
          final items = pickup['items'] as List? ?? [];
          final created = pickup['created_at'] ?? '';
          final jadwal = pickup['jadwal'] ?? '';
          final newStatus = pickup['status'] ?? 'menunggu';
          final biayaJasa = int.tryParse('${data['biaya_jasa'] ?? 0}') ?? 0;

          final catNames = items
              .map((i) => (i['category']?['nama_kelas'] ?? '').toString())
              .where((s) => s.isNotEmpty)
              .join(' + ');
          final totalBerat = items.fold(
            0.0,
            (sum, i) =>
                sum + (double.tryParse('${i['berat_estimasi'] ?? 0}') ?? 0),
          );

          // Detect admin rejection: status changed to 'dibatalkan' but user didn't do it
          if (fromPolling &&
              newStatus == 'dibatalkan' &&
              _status != 'dibatalkan' &&
              !_isSelfCancelled) {
            _stopPolling();
            setState(() {
              _status = newStatus;
            });
            if (mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: const Row(
                    children: [
                      Icon(
                        Icons.cancel_outlined,
                        color: Colors.redAccent,
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Permintaan Ditolak',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  content: const Text(
                    'Maaf, permintaan penjemputan Anda telah ditolak oleh admin. Anda dapat mengajukan permintaan baru.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _goHome();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Kembali ke Beranda',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            }
            return;
          }

          // Stop polling when terminal status reached
          if (newStatus == 'selesai' || newStatus == 'dibatalkan') {
            _stopPolling();
          }

          setState(() {
            _petugasName = petugas?['nama'] ?? 'Menunggu petugas...';
            _bankSampah = petugas?['alamat'] ?? '-';
            _status = newStatus;
            _biayaJasa = biayaJasa;
            _createdText = _formatWaktuIndo(created);
            _jadwalText = _formatWaktuIndo(jadwal);
            _itemsSummary =
                '$catNames | Est: ${totalBerat.toStringAsFixed(0)} kg';
            _latitude = double.tryParse('${pickup['latitude'] ?? ''}') ?? _latitude;
            _longitude = double.tryParse('${pickup['longitude'] ?? ''}') ?? _longitude;
            _petugasLatitude = double.tryParse('${pickup['petugas_latitude'] ?? ''}');
            _petugasLongitude = double.tryParse('${pickup['petugas_longitude'] ?? ''}');
          });

          final pLat = _petugasLatitude;
          final pLng = _petugasLongitude;
          final isAktif = newStatus == 'diterima' || newStatus == 'dijemput';
          if (isAktif &&
              pLat != null &&
              pLng != null &&
              (pLat != _lastPetugasLat || pLng != _lastPetugasLng)) {
            _lastPetugasLat = pLat;
            _lastPetugasLng = pLng;
            _fetchRute();
          }
        }
      }
      if (await handleUnauthorized(response.statusCode)) return;
    } catch (_) {}
  }

  double _hitungJarak(double lat1, double lon1, double lat2, double lon2) {
    const double radiusBumi = 6371.0;
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);
    final double a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radiusBumi * c;
  }

  double _deg2rad(double deg) => deg * math.pi / 180.0;

  Future<void> _fetchRute() async {
    final double? pLat = _petugasLatitude;
    final double? pLng = _petugasLongitude;
    final double? tLat = _latitude;
    final double? tLng = _longitude;
    if (pLat == null || pLng == null || tLat == null || tLng == null) return;

    final double jarak = _hitungJarak(tLat, tLng, pLat, pLng);
    if (mounted) {
      setState(() => _petugasJarakKm = jarak);
    }

    final String url = 'https://router.project-osrm.org/route/v1/driving/'
        '$tLng,$tLat;$pLng,$pLat?overview=full&geometries=geojson';

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final coords =
            data['routes']?[0]?['geometry']?['coordinates'] as List? ?? [];
        final points = coords
            .whereType<List>()
            .map((c) => LatLng(
                  (c[1] as num).toDouble(),
                  (c[0] as num).toDouble(),
                ))
            .toList();
        if (mounted && points.length > 1) {
          setState(() => _routePoints = points);
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _routePoints = [LatLng(tLat, tLng), LatLng(pLat, pLng)];
      });
    }
  }

  String _formatWaktuIndo(String isoStr) {
    final parsed = DateTime.tryParse(isoStr);
    if (parsed == null) return '-';
    final waktu = tz.TZDateTime.from(parsed, tz.local);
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
    return '${waktu.day} ${bulan[waktu.month]} ${waktu.year} • ${waktu.hour.toString().padLeft(2, '0')}.${waktu.minute.toString().padLeft(2, '0')} WIB';
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Kembali ke beranda sesuai peran akun yang login (halaman dibuat ulang → otomatis refresh).
  Future<void> _goHome() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userId = prefs.getInt('user_id');
    final isPetugas = prefs.getString('user_peran') == 'petugas';

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => isPetugas
            ? LandingPetugasScreen(token: token, userId: userId)
            : LandingScreen(token: token, userId: userId),
      ),
      (route) => false,
    );
  }

  List<MapEntry<WasteItem, int>> _getSelected(List<WasteItem> items) {
    return items
        .where((item) => (widget.quantities[item.name] ?? 0) > 0)
        .map((item) => MapEntry(item, widget.quantities[item.name]!))
        .toList();
  }

  int get _totalWeight => widget.quantities.values.fold(0, (s, q) => s + q);

  String _formatPoints(int amount) {
    final s = amount.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${amount < 0 ? '-' : ''}${buf.toString()} Poin';
  }

  String _formatRupiah(int amount) {
    final s = amount.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${amount < 0 ? '-' : ''}Rp $buf';
  }

  String get _estimasiTiba {
    final now = TimeOfDay.now();
    final tiba = TimeOfDay(hour: (now.hour + 1) % 24, minute: now.minute);
    return '${tiba.hour.toString().padLeft(2, '0')}.${tiba.minute.toString().padLeft(2, '0')}';
  }

  void _showBatalkanDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Batalkan Penjemputan?'),
        content: const Text(
          'Apakah kamu yakin ingin membatalkan penjemputan sampah ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _cancelPickup();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelPickup() async {
    if (widget.pickupId == null) {
      // No ID yet (not submitted), just pop
      if (mounted) _goHome();
      return;
    }
    try {
      _isSelfCancelled = true;
      _stopPolling();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        if (mounted) _goHome();
        return;
      }

      final response = await http
          .post(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.pickupRequests}/${widget.pickupId}/status',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'status': 'dibatalkan'}),
          )
          .timeout(const Duration(seconds: 10));

      if (mounted) {
        if (response.statusCode == 200) {
          setState(() => _status = 'dibatalkan');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permintaan penjemputan berhasil dibatalkan.'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          if (await handleUnauthorized(response.statusCode)) return;
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal membatalkan. Coba lagi.'),
              backgroundColor: Colors.red,
            ),
          );
          _isSelfCancelled = false;
          _startPolling(); // Resume polling
          return;
        }
        _goHome();
      }
    } catch (_) {
      _isSelfCancelled = false;
      _startPolling();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Koneksi gagal. Coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ─── Timeline Builder Helper ───────────────────────────────────────────────

  Widget _buildTimelineItem({
    required Widget icon,
    required String title,
    required String statusText,
    required Color statusColor,
    required Color statusBgColor,
    required String description,
    required String timeText,
    Widget? detailsWidget,
    bool isLast = false,
    bool isCurrent = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            icon,
            if (!isLast)
              Container(
                width: 2,
                height: detailsWidget != null ? 140 : 80,
                color: isCurrent
                    ? const Color(0xFF43A047)
                    : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCurrent ? const Color(0xFFE8F5E9) : Colors.transparent,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isLast && !isCurrent
                            ? Colors.grey
                            : Colors.black87,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 10,
                    color: isLast && !isCurrent
                        ? Colors.grey.shade400
                        : Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 10,
                      color: isLast && !isCurrent
                          ? Colors.grey.shade400
                          : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeText,
                      style: TextStyle(
                        fontSize: 9,
                        color: isLast && !isCurrent
                            ? Colors.grey.shade400
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
                if (detailsWidget != null) ...[
                  const SizedBox(height: 10),
                  detailsWidget,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final selectedBernilai = _getSelected(bernilaiItems);
    final selectedTakBernilai = _getSelected(takBernilaiItems);

    final bool isSelesai = _status == 'selesai';
    final bool isDibatalkan = _status == 'dibatalkan';
    final bool isDiterima =
        _status == 'diterima' || _status == 'dijemput' || _status == 'selesai';
    final bool isDijemput = _status == 'dijemput' || _status == 'selesai';
    final bool showPetugas = _status == 'diterima' || _status == 'dijemput';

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
                  // Map Preview — OpenStreetMap via flutter_map
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    height: 180,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                        width: 1.5,
                      ),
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
                                  if (_routePoints.length > 1)
                                    PolylineLayer(
                                      polylines: [
                                        Polyline(
                                          points: _routePoints,
                                          strokeWidth: 4,
                                          color: const Color(0xFF2E7D32),
                                        ),
                                      ],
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
                                          size: 40,
                                        ),
                                      ),
                                      if (showPetugas &&
                                          _petugasLatitude != null &&
                                          _petugasLongitude != null)
                                        Marker(
                                          point: LatLng(_petugasLatitude!,
                                              _petugasLongitude!),
                                          width: 50,
                                          height: 50,
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            padding: const EdgeInsets.all(2),
                                            child: const Icon(
                                              Icons.two_wheeler,
                                              color: Color(0xFFF57C00),
                                              size: 36,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              if (showPetugas && _petugasJarakKm != null)
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.two_wheeler,
                                            color: Color(0xFFF57C00), size: 14),
                                        const SizedBox(width: 4),
                                        const Text('Petugas: ',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.black87)),
                                        Text(
                                          '${_petugasJarakKm!.toStringAsFixed(1)} km',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87),
                                        ),
                                      ],
                                    ),
                                  ),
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
                                          widget.address,
                                          style: const TextStyle(
                                              fontSize: 10, color: Colors.black87),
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
                                  'Memuat Peta...',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.address,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.black54),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                  ),

                  Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/jam-pasir.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.hourglass_empty_outlined,
                                  color: Color(0xFF43A047),
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isSelesai
                                        ? 'Penjemputan Selesai'
                                        : isDibatalkan
                                        ? 'Dibatalkan'
                                        : isDijemput
                                        ? 'Sedang Dijemput'
                                        : isDiterima
                                        ? 'Petugas Ditugaskan'
                                        : 'Menunggu Penugasan',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isSelesai
                                        ? 'Penjemputan telah selesai!'
                                        : isDibatalkan
                                        ? 'Penjemputan telah dibatalkan.'
                                        : isDijemput
                                        ? 'Petugas sedang menuju lokasi Anda!'
                                        : isDiterima
                                        ? 'Petugas sudah ditugaskan, menunggu jadwal penjemputan.'
                                        : 'Menunggu admin menugaskan petugas untuk penjemputan Anda.',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 36,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final totalWidth = constraints.maxWidth;
                              const carWidth = 36.0;
                              final progress = isSelesai
                                  ? 1.0
                                  : isDijemput
                                  ? 0.75
                                  : isDibatalkan
                                  ? 0.0
                                  : isDiterima
                                  ? 0.45
                                  : 0.2;
                              return Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  Container(
                                    height: 6,
                                    width: totalWidth,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  AnimatedBuilder(
                                    animation: _progressAnim,
                                    builder: (context, child) {
                                      return Container(
                                        height: 6,
                                        width:
                                            totalWidth *
                                            _progressAnim.value *
                                            progress,
                                        decoration: BoxDecoration(
                                          color: isDibatalkan
                                              ? Colors.redAccent
                                              : const Color(0xFF43A047),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  AnimatedBuilder(
                                    animation: _progressAnim,
                                    builder: (context, child) {
                                      final leftOffset =
                                          (totalWidth - carWidth) *
                                          _progressAnim.value *
                                          progress;
                                      return Positioned(
                                        left: leftOffset,
                                        child: Image.asset(
                                          'assets/images/pickup-penjemputan.png',
                                          width: carWidth,
                                          height: 24,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                                Icons.local_shipping,
                                                color: Color(0xFF43A047),
                                                size: 20,
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Estimasi Tiba $_estimasiTiba',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Petugas Penjemputan',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.assignment_outlined,
                                color: Color(0xFF43A047),
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.grey.shade200,
                              child: const Icon(
                                Icons.person,
                                color: Colors.grey,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _petugasName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Color(0xFF43A047),
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _bankSampah,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Column(
                    children: [
                      _buildTimelineItem(
                        icon: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _status != 'menunggu'
                                ? const Color(0xFF2E7D32)
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: _status != 'menunggu'
                                ? Colors.white
                                : Colors.grey,
                            size: 18,
                          ),
                        ),
                        title: 'Permintaan Diajukan',
                        statusText: _status != 'menunggu'
                            ? '✓ Selesai'
                            : '⏳ Menunggu',
                        statusColor: _status != 'menunggu'
                            ? const Color(0xFF2E7D32)
                            : Colors.grey,
                        statusBgColor: _status != 'menunggu'
                            ? const Color(0xFFE8F5E9)
                            : Colors.grey.shade200,
                        description:
                            'Permintaan penjemputan Anda telah diterima oleh sistem',
                        timeText: _createdText,
                        detailsWidget: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEEEEE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Kategori: $_itemsSummary',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      _buildTimelineItem(
                        icon: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isDiterima
                                ? const Color(0xFF2E7D32)
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: isDiterima ? Colors.white : Colors.grey,
                            size: 18,
                          ),
                        ),
                        title: 'Penjemput Diterima',
                        statusText: isDiterima ? '✓ Selesai' : '⏳ Menunggu',
                        statusColor: isDiterima
                            ? const Color(0xFF2E7D32)
                            : Colors.grey,
                        statusBgColor: isDiterima
                            ? const Color(0xFFE8F5E9)
                            : Colors.grey.shade200,
                        description: isDiterima
                            ? 'Petugas ${_petugasName == 'Menunggu petugas...' ? '' : _petugasName} telah ditugaskan dan akan menjemput sesuai jadwal'
                            : 'Menunggu admin memverifikasi permintaan',
                        timeText: isDiterima ? _jadwalText : '-',
                      ),
                      _buildTimelineItem(
                        icon: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isDijemput && !isSelesai
                                ? const Color(0xFF1E88E5)
                                : isSelesai
                                ? const Color(0xFF2E7D32)
                                : isDiterima
                                ? Colors.orange
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDijemput && !isSelesai
                                ? Icons.local_shipping
                                : isSelesai
                                ? Icons.check
                                : Icons.calendar_month,
                            color: isDiterima || isDijemput || isSelesai
                                ? Colors.white
                                : Colors.grey,
                            size: 18,
                          ),
                        ),
                        title: 'Dijadwalkan',
                        statusText: isDijemput || isSelesai
                            ? '✓ Selesai'
                            : isDiterima
                            ? '🟠 Menunggu Jemput'
                            : '⏳ Belum Dijadwalkan',
                        statusColor: isDijemput || isSelesai
                            ? const Color(0xFF2E7D32)
                            : isDiterima
                            ? Colors.orange.shade800
                            : Colors.grey,
                        statusBgColor: isDijemput || isSelesai
                            ? const Color(0xFFE8F5E9)
                            : isDiterima
                            ? const Color(0xFFFFF3E0)
                            : Colors.grey.shade200,
                        description:
                            'Penjemputan dijadwalkan pada waktu berikut',
                        timeText: isDiterima ? _jadwalText : '-',
                        isCurrent: isDiterima && !isDijemput,
                      ),
                      _buildTimelineItem(
                        icon: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelesai
                                ? const Color(0xFF2E7D32)
                                : isDijemput
                                ? const Color(0xFF1E88E5)
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSelesai
                                ? Icons.check
                                : isDijemput
                                ? Icons.local_shipping
                                : Icons.local_shipping,
                            color: isSelesai || isDijemput
                                ? Colors.white
                                : Colors.grey,
                            size: 18,
                          ),
                        ),
                        title: 'Dalam Perjalanan',
                        statusText: isSelesai
                            ? '✓ Selesai'
                            : _status == 'dijemput'
                            ? '🟡 Berlangsung'
                            : '⏳ Menunggu',
                        statusColor: isSelesai
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF1565C0),
                        statusBgColor: isSelesai
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFE3F2FD),
                        description: 'Petugas sedang menuju lokasi Anda',
                        timeText: _jadwalText,
                        isCurrent: isDijemput && !isSelesai,
                      ),
                      _buildTimelineItem(
                        icon: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelesai
                                ? const Color(0xFF2E7D32)
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: isSelesai ? Colors.white : Colors.grey,
                            size: 18,
                          ),
                        ),
                        title: 'Penjemputan Selesai',
                        statusText: isSelesai ? '✓ Selesai' : '⏳ Menunggu',
                        statusColor: isSelesai
                            ? const Color(0xFF2E7D32)
                            : Colors.grey,
                        statusBgColor: isSelesai
                            ? const Color(0xFFE8F5E9)
                            : Colors.grey.shade200,
                        description:
                            'Petugas telah menyelesaikan penjemputan dan poin masuk ke akun',
                        timeText: isSelesai ? _jadwalText : 'Menunggu...',
                        isLast: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              'Detail Penjemputan',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.home_outlined,
                              color: Color(0xFF43A047),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.address,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (selectedBernilai.isNotEmpty) ...[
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
                          if (selectedBernilai.isNotEmpty)
                            const SizedBox(height: 6),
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
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi Berat',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '$_totalWeight Kg',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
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
                        _IncomeRow(
                          label: 'Estimasi Poin',
                          value: _formatPoints(widget.totalIncome),
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        _IncomeRow(
                          label: 'Total Poin Diterima',
                          value: _formatPoints(widget.totalIncome),
                          isBold: true,
                          valueColor: const Color(0xFF2E7D32),
                        ),
                        const SizedBox(height: 12),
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
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.payments_outlined,
                                color: Color(0xFFF57F17),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Biaya jasa penjemputan: ${_formatRupiah(_biayaJasa)} — dihitung otomatis dari jarak petugas dan dibayar langsung ke petugas (tunai).',
                                  style: const TextStyle(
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
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _goHome,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF43A047), width: 1.5),
                  foregroundColor: const Color(0xFF43A047),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home_outlined, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Beranda',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _showBatalkanDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel_outlined, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Batalkan',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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

class _IncomeRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _IncomeRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.black87,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.black87 : Colors.black54,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
