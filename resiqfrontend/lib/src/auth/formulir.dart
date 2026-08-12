import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../config/config.dart';
import '../landing/landing.dart';
import 'login_screen.dart';

class FormulirScreen extends StatefulWidget {
  final String email;
  final String password;

  const FormulirScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  State<FormulirScreen> createState() => _FormulirScreenState();
}

class _FormulirScreenState extends State<FormulirScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _jenisPenggunaController = TextEditingController(text: 'pengguna');
  final TextEditingController _jenisTempatTinggalController = TextEditingController();
  
  bool _isAgreed = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email;
  }

  Future<void> _handleRegister() async {
    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final alamat = _alamatController.text.trim();
    final jenisTempatTinggal = _jenisTempatTinggalController.text.trim();

    if (nama.isEmpty || email.isEmpty || phone.isEmpty || alamat.isEmpty || jenisTempatTinggal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda harus menyetujui Syarat & Ketentuan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.register}');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'nama': nama,
          'surel': email,
          'kata_sandi': widget.password,
          'nomor_hp': phone,
          'alamat': alamat,
          'jenis_tempat_tinggal': jenisTempatTinggal,
        }),
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        final loginResponse = await http.post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'surel': email, 'kata_sandi': widget.password}),
        ).timeout(const Duration(seconds: 5));

        final loginData = jsonDecode(loginResponse.body);

        if (loginResponse.statusCode == 200 && loginData['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', loginData['token']);
          await prefs.setInt('user_id', loginData['user']['id']);
          await prefs.setString('user_nama', loginData['user']['nama']);
          await prefs.setString('user_surel', loginData['user']['surel']);
          await prefs.setString('user_peran', loginData['user']['peran']);
          await prefs.setString('user_alamat', loginData['user']['alamat'] ?? '');
          await prefs.setInt('user_saldo_poin', loginData['user']['saldo_poin'] ?? 0);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registrasi berhasil! Selamat datang, ${loginData['user']['nama']}!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => LandingScreen(
                  token: loginData['token'],
                  userId: loginData['user']['id'],
                ),
              ),
              (route) => false,
            );
          }
          return;
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrasi berhasil! Silakan masuk.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
        return;
      } else {
        final errorMessage = data['message'] ?? 'Gagal mendaftar. Silakan coba lagi.';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      try {
        final uriBackup = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.register}');
        final response = await http.post(
          uriBackup,
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({
            'nama': nama,
            'surel': email,
            'kata_sandi': widget.password,
            'nomor_hp': phone,
            'alamat': alamat,
            'jenis_tempat_tinggal': jenisTempatTinggal,
          }),
        ).timeout(const Duration(seconds: 3));

        final data = jsonDecode(response.body);

        if (response.statusCode == 201 && data['success'] == true) {
          final loginResponse = await http.post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({'surel': email, 'kata_sandi': widget.password}),
          ).timeout(const Duration(seconds: 3));

          final loginData = jsonDecode(loginResponse.body);

          if (loginResponse.statusCode == 200 && loginData['success'] == true) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', loginData['token']);
            await prefs.setInt('user_id', loginData['user']['id']);
            await prefs.setString('user_nama', loginData['user']['nama']);
            await prefs.setString('user_surel', loginData['user']['surel']);
            await prefs.setString('user_peran', loginData['user']['peran']);
            await prefs.setString('user_alamat', loginData['user']['alamat'] ?? '');
            await prefs.setInt('user_saldo_poin', loginData['user']['saldo_poin'] ?? 0);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Registrasi berhasil! Selamat datang, ${loginData['user']['nama']}!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => LandingScreen(
                    token: loginData['token'],
                    userId: loginData['user']['id'],
                  ),
                ),
                (route) => false,
              );
            }
            return;
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Registrasi berhasil! Silakan masuk.'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
          return;
        } else {
          final errorMessage = data['message'] ?? 'Gagal mendaftar. Silakan coba lagi.';
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      } catch (_) {}

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat terhubung ke server backend: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _alamatController.dispose();
    _jenisPenggunaController.dispose();
    _jenisTempatTinggalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lengkapi data di bawah ini',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              _buildLabel('Nama Lengkap'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _namaController,
                hintText: 'Masukkan Nama Lengkap',
              ),
              const SizedBox(height: 16),
              _buildLabel('E-mail'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _emailController,
                hintText: 'Masukkan E-mail',
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
              ),
              const SizedBox(height: 16),
              _buildLabel('Nomor Handphone'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _phoneController,
                hintText: 'Masukkan Nomor Handphone',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              _buildLabel('Jenis Pengguna'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _jenisPenggunaController,
                hintText: 'Jenis Pengguna',
                readOnly: true,
              ),
              const SizedBox(height: 16),
              _buildLabel('Alamat'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _alamatController,
                hintText: 'Masukkan Alamat',
              ),
              const SizedBox(height: 16),
              _buildLabel('Jenis Tempat Tinggal'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _jenisTempatTinggalController,
                hintText: 'Masukkan Jenis Tempat Tinggal',
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _isAgreed,
                      activeColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _isAgreed = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                        children: [
                          TextSpan(text: 'Saya setuju dengan '),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: TextStyle(
                              color: Color(0xFF4285F4),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' juga '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: TextStyle(
                              color: Color(0xFF4285F4),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' yang ditetapkan oleh Binova'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Lanjut',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: const TextStyle(fontSize: 13, color: Colors.black),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }
}
