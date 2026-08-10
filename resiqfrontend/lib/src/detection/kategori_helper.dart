import 'package:flutter/material.dart';

String mapDeteksiLabelKeKategori(String label) {
  final l = label.toLowerCase().trim();

  final isBahanOrganik =
      l.contains('organik') ||
      l.contains('organic') ||
      l.contains('biological') ||
      l.contains('biolog') ||
      l.contains('makanan') ||
      l.contains('kompos') ||
      l.contains('ганич');
  final isB3 =
      l.contains('b3') ||
      l.contains('bahaya') ||
      l.contains('beracun') ||
      l.contains('residu') ||
      l.contains('campuran') ||
      l.contains('battery') ||
      l.contains('popok') ||
      l.contains('medis') ||
      l.contains('kimia') ||
      l.contains('berbahaya');

  if (isBahanOrganik && !l.contains('anorganik')) {
    return 'Organik';
  }
  if (isB3) {
    return 'B3';
  }
  return 'Anorganik';
}

IconData ikonKategori(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'organik':
      return Icons.eco_outlined;
    case 'b3':
      return Icons.dangerous_outlined;
    default:
      return Icons.recycling;
  }
}

Color warnaKategori(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'organik':
      return const Color(0xFF66BB6A);
    case 'b3':
      return const Color(0xFFFF7043);
    default:
      return const Color(0xFF42A5F5);
  }
}
