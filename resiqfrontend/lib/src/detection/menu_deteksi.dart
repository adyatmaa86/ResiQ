import 'package:flutter/material.dart';
import 'scan_sampah.dart';

class MenuDeteksiScreen extends StatelessWidget {
  const MenuDeteksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: Stack(
        children: [
          // Background Image Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.4,
            child: Stack(
              children: [
                // The main illustration image
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/foto-deteksi-sampah.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE8F5E9),
                      child: const Center(
                        child: Icon(Icons.image, size: 64, color: Colors.green),
                      ),
                    ),
                  ),
                ),
                // Gradient to blend bottom of image
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          const Color(0xFFF7F8F6).withValues(alpha: 0.1),
                          const Color(0xFFF7F8F6),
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

          // Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),

          // Content Box overlapping the image
          Positioned.fill(
            top: MediaQuery.of(context).size.height * 0.32,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF7F8F6),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title & Description
                    const Text(
                      'Scan Sampahmu',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4D2E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Dapatkan nilai & dampaknya dalam 1 scan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Card 1: Scan Sampahmu (Navigates to ScanSampahScreen)
                    _buildMenuCard(
                      context: context,
                      title: 'Scan Sampahmu',
                      subtitle: 'Identifikasi sampah, jenis sampah secara cepat',
                      iconAsset: 'assets/images/scan-sampahmu.png',
                      defaultIcon: Icons.qr_code_scanner,
                      cardBg: const Color(0xFFE6EBE4),
                      iconColor: const Color(0xFF2E7D32),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ScanSampahScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Card 2: Dapatkan Nilainya
                    _buildMenuCard(
                      context: context,
                      title: 'Dapatkan Nilainya',
                      subtitle: 'Lihat estimasi nilai sampah kamu secara cepat',
                      iconAsset: 'assets/images/dapatkan-nilainya.png',
                      defaultIcon: Icons.monetization_on_outlined,
                      cardBg: const Color(0xFFF7EFE5),
                      iconColor: const Color(0xFFD84315),
                      onTap: () {
                        // Action for Dapatkan Nilainya (TBD)
                      },
                    ),
                    const SizedBox(height: 16),

                    // Card 3: Jemput Sampahnya
                    _buildMenuCard(
                      context: context,
                      title: 'Jemput Sampahnya',
                      subtitle: 'Jadwalkan penjemputan sampah dengan mudah',
                      iconAsset: 'assets/images/jemput-sampahnya.png',
                      defaultIcon: Icons.local_shipping_outlined,
                      cardBg: const Color(0xFFE3EDF7),
                      iconColor: const Color(0xFF1565C0),
                      onTap: () {
                        // Action for Jemput Sampahnya (TBD)
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String iconAsset,
    required IconData defaultIcon,
    required Color cardBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                iconAsset,
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  defaultIcon,
                  size: 28,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Text details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4D2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
