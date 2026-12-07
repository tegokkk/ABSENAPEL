import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../app/config.dart';
import '../../app/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with WidgetsBindingObserver {
  LocationPermission _locationPermission = LocationPermission.denied;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).refreshProfile();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    final perm = await Geolocator.checkPermission();
    if (mounted) {
      setState(() {
        _locationPermission = perm;
      });
    }
  }

  void _openEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
  }

  void _showServerConfigDialog() {
    final urlController = TextEditingController(text: AppConfig.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.dns_rounded, color: AppTheme.accent, size: 22),
            SizedBox(width: 8),
            Text('Konfigurasi Endpoint API', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ubah alamat backend server API (gunakan localhost:5000 jika via ADB reverse, atau IP LAN):',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: urlController,
              autocorrect: false,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'http://localhost:5000',
                labelText: 'Base URL API',
                prefixIcon: Icon(Icons.link_rounded, size: 20),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await AppConfig.resetBaseUrl();
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Reset'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (urlController.text.trim().isNotEmpty) {
                await AppConfig.setBaseUrl(urlController.text.trim());
              }
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 40),
              backgroundColor: AppTheme.primary,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi Keluar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Smart Attendance di perangkat ini?',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final auth = Provider.of<AuthProvider>(context, listen: false);
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              minimumSize: const Size(84, 40),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    final isLocationGranted = _locationPermission == LocationPermission.always ||
        _locationPermission == LocationPermission.whileInUse;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
        actions: [
          TextButton.icon(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit Profil'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Student ID Card
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.cardShadow,
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.badge_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text(
                            'KARTU PRESENSI DIGITAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'AKTIF',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Colors.white24),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _openEditProfile,
                        child: Stack(
                          children: [
                            UserAvatar(
                              name: user?.name ?? 'Mahasiswa',
                              profilePicture: user?.profilePicture,
                              size: 62,
                              isCircle: true,
                              borderColor: Colors.white54,
                              borderWidth: 2,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 11, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Mahasiswa Polinela',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NPM: ${user?.npm ?? '-'}',
                              style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kelas: ${user?.kelas ?? '-'} • Manajemen Informatika',
                              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Politeknik Negeri Lampung',
                    style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6), fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Personal & Contact Info Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Data Pribadi & Kontak',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                ),
                InkWell(
                  onTap: _openEditProfile,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      'Lengkapi / Ubah',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  _contactTile(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user?.email,
                    onTap: _openEditProfile,
                  ),
                  const Divider(height: 1, color: AppTheme.border),
                  _contactTile(
                    icon: Icons.phone_android_rounded,
                    label: 'Nomor HP / WhatsApp',
                    value: user?.noHp,
                    onTap: _openEditProfile,
                  ),
                  const Divider(height: 1, color: AppTheme.border),
                  _contactTile(
                    icon: Icons.home_outlined,
                    label: 'Alamat Domisili',
                    value: user?.alamat,
                    onTap: _openEditProfile,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Device Permissions Section
            const Text(
              'Izin Perangkat & Sensor',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isLocationGranted ? AppTheme.success : AppTheme.warning).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isLocationGranted ? Icons.location_on_rounded : Icons.location_off_rounded,
                        color: isLocationGranted ? AppTheme.success : AppTheme.warning,
                        size: 20,
                      ),
                    ),
                    title: const Text('Izin Lokasi (GPS)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      isLocationGranted ? 'Aktif dan diizinkan' : 'Belum diizinkan / ditolak',
                      style: TextStyle(
                        fontSize: 12,
                        color: isLocationGranted ? AppTheme.success : AppTheme.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: OutlinedButton(
                      onPressed: () async {
                        await Geolocator.openAppSettings();
                        await _checkPermissions();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(72, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      child: const Text('Atur Izin', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const Divider(height: 1, color: AppTheme.border),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: AppTheme.accent, size: 20),
                    ),
                    title: const Text('Kamera Depan', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    subtitle: const Text('Digunakan untuk verifikasi selfie', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    trailing: OutlinedButton(
                      onPressed: () async {
                        await Geolocator.openAppSettings();
                        await _checkPermissions();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(72, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      child: const Text('Atur Izin', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // System Settings
            const Text(
              'Pengaturan Sistem',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryNavy.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.dns_rounded, color: AppTheme.primaryNavy, size: 20),
                    ),
                    title: const Text('Server API Backend', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    subtitle: Text(AppConfig.baseUrl, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.accent),
                      onPressed: _showServerConfigDialog,
                    ),
                  ),
                  const Divider(height: 1, color: AppTheme.border),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.textSecondary.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.info_outline_rounded, color: AppTheme.textSecondary, size: 20),
                    ),
                    title: const Text('Versi Aplikasi', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    subtitle: const Text('Smart Attendance Mobile v1.0.0 (Flutter)', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Logout Button
            OutlinedButton.icon(
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
              label: const Text('KELUAR DARI AKUN', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w800, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.errorBorder, width: 1.5),
                backgroundColor: AppTheme.errorBg.withOpacity(0.4),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _contactTile({
    required IconData icon,
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    final hasValue = value != null && value.trim().isNotEmpty;
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.accent.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppTheme.accent, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
      subtitle: Text(
        hasValue ? value : 'Belum ditambahkan (ketuk untuk isi)',
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
          color: hasValue ? AppTheme.textPrimary : AppTheme.textMuted,
          fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.textMuted),
    );
  }
}
