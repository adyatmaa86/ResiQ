import 'dart:io';
import 'package:flutter/material.dart';
import 'kategori_helper.dart';
import 'scanner_page.dart';

class ScanSampahScreen extends StatelessWidget {
  final String? predictedLabel;
  final double? confidence;
  final String? imagePath;

  const ScanSampahScreen({
    super.key,
    this.predictedLabel,
    this.confidence,
    this.imagePath,
  });

  // Simple helper to get category info based on detected label
  Map<String, dynamic> _getWasteDetails(String? label) {
    if (label == null) {
      return {'name': 'Belum Dideteksi', 'points': '+0', 'price': 'Rp 0'};
    }

    switch (mapDeteksiLabelKeKategori(label)) {
      case 'Anorganik':
        return {'name': 'Anorganik', 'points': '+0', 'price': '200 Poin/kg'};
      case 'Organik':
        return {'name': 'Organik', 'points': '+0', 'price': '0 Poin'};
      case 'B3':
        return {'name': 'B3', 'points': '+0', 'price': '0 Poin'};
      default:
        return {'name': label.toUpperCase(), 'points': '+0', 'price': '0 Poin'};
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasResult = predictedLabel != null && imagePath != null;
    final details = _getWasteDetails(predictedLabel);
    final accuracyPercent = confidence != null
        ? (confidence! * 100).toStringAsFixed(1)
        : '0.0';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Scan Sampah',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title & Subtitle
            Text(
              hasResult ? 'Hasil Deteksi AI' : 'Scan Sampahmu',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4D2E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasResult
                  ? 'Berikut adalah klasifikasi sampah Anda dengan akurasi $accuracyPercent%'
                  : 'Dapatkan nilai & dampaknya dalam 1 scan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // AI Scan Image Panel with Button Overlay
            Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Scan Preview Image (either captured image file or placeholder asset)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: hasResult
                      ? Image.file(
                          File(imagePath!),
                          width: double.infinity,
                          height: 280,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          'assets/images/ai-scan-photo.png',
                          width: double.infinity,
                          height: 280,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 280,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.qr_code_scanner,
                                    size: 80,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                        ),
                ),

                // Button Overlay (AI Scan | 1 Detik / Rescan)
                Positioned(
                  bottom: -22,
                  left: 20,
                  right: 20,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScannerScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFC5E1A5), Color(0xFFA5D6A7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          hasResult ? 'Scan Ulang' : 'AI Scan | 1 Detik',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4D2E),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 46), // Extra spacing for the overlay button
            // Card 1: Nilai Ekonomi
            _buildResultCard(
              title: 'Nilai Ekonomi',
              description: hasResult
                  ? 'Poin yang diperoleh dari deteksi'
                  : 'Nilai dari sampah yang sudah di Scan',
              iconAsset: 'assets/images/nilai-ekonomi.png',
              defaultIcon: Icons.monetization_on,
              valueLabel: details['points'],
              valueIcon: Icons.circle,
              valueIconColor: Colors.amber,
              onPressed: () {},
            ),
            const SizedBox(height: 14),

            // Card 2: Jenis Sampah
            _buildResultCard(
              title: hasResult ? 'Jenis: ${details['name']}' : 'Jenis Sampah',
              description: hasResult
                  ? 'Kategori material hasil klasifikasi'
                  : 'Nilai dari sampah yang sudah di Scan',
              iconAsset: 'assets/images/jenis-sampah.png',
              defaultIcon: Icons.delete_outline,
              valueLabel: details['price'],
              valueIcon: Icons.monetization_on,
              valueIconColor: Colors.orange,
              onPressed: () {},
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard({
    required String title,
    required String description,
    required String iconAsset,
    required IconData defaultIcon,
    required String valueLabel,
    required IconData valueIcon,
    required Color valueIconColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E6E6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Left Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(6),
            child: Image.asset(
              iconAsset,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(defaultIcon, size: 24, color: const Color(0xFF1B4D2E)),
            ),
          ),
          const SizedBox(width: 12),

          // Title & Description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4D2E),
                    decoration: TextDecoration.underline,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(fontSize: 10, color: Colors.black54),
                ),
              ],
            ),
          ),

          // Value and Action Button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Value Badge (e.g. +30 or Rp 3.500)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(valueIcon, size: 14, color: valueIconColor),
                  const SizedBox(width: 4),
                  Text(
                    valueLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Button "Lihat"
              Container(
                height: 24,
                width: 66,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7CB342), Color(0xFF558B2F)],
                  ),
                ),
                child: TextButton(
                  onPressed: onPressed,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Lihat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
