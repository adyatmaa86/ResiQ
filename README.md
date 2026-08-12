<div align="center">

# ♻️ ResiQ

### Solusi Cerdas Pengelolaan Sampah Berbasis AI

![Flutter](https://img.shields.io/badge/Flutter-3.12-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Laravel](https://img.shields.io/badge/Laravel-12-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![TensorFlow Lite](https://img.shields.io/badge/TensorFlow%20Lite-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)
![Gemini AI](https://img.shields.io/badge/Gemini%20AI-4285F4?style=for-the-badge&logo=google&logoColor=white)
![Gemastik](https://img.shields.io/badge/GEMASTIK-2026-7C3AED?style=for-the-badge)

**ResiQ** adalah aplikasi pengelolaan sampah yang memanfaatkan kecerdasan buatan untuk memilah sampah, menjadwalkan penjemputan, dan memberikan hadiah bagi pengguna yang aktif berkontribusi menjaga lingkungan. 🚮✨

</div>

---

## 🚀 Fitur Utama

| Fitur | Deskripsi |
| :--- | :--- |
| 🔍 **AI Scan Sampah** | Deteksi & klasifikasi jenis sampah secara real-time menggunakan model **TensorFlow Lite** |
| 🗓️ **Penjemputan Sampah** | Ajukan penjemputan dengan pelacakan lokasi petugas secara **real-time** (maps) |
| 🏆 **Program Loyalitas** | Kumpulkan poin dari setiap pemindaian & penjemputan, lalu tukarkan dengan reward |
| 🤖 **ResiQ AI** | Asisten cerdas berbasis **Gemini AI** untuk menjawab pertanyaan seputar pengelolaan sampah |
| 📚 **Edukasi Sampah** | Materi edukasi kategori sampah untuk meningkatkan kesadaran lingkungan |
| 👮 **Peran Petugas** | Aplikasi khusus petugas untuk menerima tugas, memproses, dan melihat riwayat penjemputan |
| 🔔 **Notifikasi Penjemputan** | Bukti foto saat sampah dijemput untuk transparansi layanan |

## 🛠️ Teknologi

### 📱 Frontend — Flutter
- **TensorFlow Lite** (`tflite_flutter`) — klasifikasi sampah on-device
- **Camera & Image Picker** — pemindaian sampah
- **flutter_map + geolocator** — pelacakan lokasi petugas
- **shared_preferences** — penyimpanan sesi pengguna

### ⚙️ Backend — Laravel
- **Laravel 12** + **Laravel Sanctum** (API autentikasi token)
- **Gemini AI** (proxy API — kunci aman tersimpan di `.env`)
- REST API terstruktur untuk scan, pickup, poin, reward, dan edukasi

## 📁 Struktur Proyek

```
ResiQ/
├── 📱 resiqfrontend/          # Aplikasi mobile (Flutter)
│   ├── lib/src/
│   │   ├── auth/              # Login & registrasi
│   │   ├── ai/                # ResiQ AI chat
│   │   ├── detection/         # Deteksi sampah (TFLite)
│   │   ├── pickup/            # Penjemputan sampah
│   │   ├── petugas/           # Aplikasi petugas
│   │   ├── profile/           # Profil & program loyalitas
│   │   └── config/            # Konfigurasi API
│   └── assets/
│       ├── images/            # Aset gambar
│       └── model/             # Model TFLite
│
└── ⚙️ ResiQBackend/           # REST API (Laravel 12)
    ├── app/Http/Controllers/  # Controller API
    ├── routes/api.php         # Definisi endpoint
    └── database/migrations/   # Skema database
```

## 🚧 Instalasi & Menjalankan

### 1. Backend (Laravel)

```bash
cd ResiQBackend

# Instal dependensi
composer install

# Konfigurasi environment
cp .env.example .env
php artisan key:generate

# Migrasi database
php artisan migrate --seed

# Jalankan server
php artisan serve
```

### 2. Frontend (Flutter)

```bash
cd resiqfrontend

# Instal dependensi
flutter pub get

# Jalankan aplikasi
flutter run
```

> **Catatan:** Secara default, aplikasi terhubung ke `http://10.0.2.2:8000` (emulator Android). Ubah `baseUrl` di `lib/src/config/config.dart` jika menggunakan perangkat atau server lain.

## 🔗 Endpoint API Utama

| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `POST` | `/api/login` | Login pengguna |
| `POST` | `/api/register` | Registrasi pengguna |
| `GET` | `/api/waste-categories` | Daftar kategori sampah |
| `POST` | `/api/scans` | Simpan hasil pemindaian |
| `POST` | `/api/pickup-requests` | Ajukan penjemputan sampah |
| `PUT` | `/api/pickup-requests/{id}/status` | Perbarui status penjemputan |
| `GET` | `/api/rewards` | Daftar reward yang tersedia |
| `POST` | `/api/redemptions` | Tukar poin dengan reward |
| `GET` | `/api/education-contents` | Konten edukasi |
| `POST` | `/api/ai/chat` | Chat dengan ResiQ AI |

## 📜 Lisensi

Didistribusikan di bawah lisensi yang tercantum pada [LICENSE.md](LICENSE.md).

---

<div align="center">

Dibuat dengan ❤️ oleh **Tim ResiQresik** untuk **Gemastik 2026**

🌱 *"Kelola sampah dengan cerdas, selamatkan bumi bersama ResiQ"* 🌱

</div>
