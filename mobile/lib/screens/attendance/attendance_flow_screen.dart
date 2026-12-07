import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart';
import 'attendance_receipt_screen.dart';

class AttendanceFlowScreen extends StatelessWidget {
  const AttendanceFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final att = Provider.of<AttendanceProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Presensi Apel Terpandu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (att.currentStep == AttendanceStep.confirmation) {
              att.goToStep(AttendanceStep.selfie);
            } else if (att.currentStep == AttendanceStep.selfie) {
              att.goToStep(AttendanceStep.location);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Modern Step Progress Bar
            _buildStepper(att),
            const Divider(height: 1, color: AppTheme.border),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: _buildCurrentStep(context, att),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepper(AttendanceProvider att) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          _stepItem(1, 'Lokasi', att.currentStep == AttendanceStep.location, att.currentPosition != null),
          _stepLine(att.currentPosition != null),
          _stepItem(2, 'Swafoto', att.currentStep == AttendanceStep.selfie, att.selfieFile != null),
          _stepLine(att.selfieFile != null),
          _stepItem(3, 'Konfirmasi', att.currentStep == AttendanceStep.confirmation, false),
        ],
      ),
    );
  }

  Widget _stepItem(int stepNumber, String title, bool isActive, bool isDone) {
    Color bg;
    Color fg;
    if (isDone) {
      bg = AppTheme.accent;
      fg = Colors.white;
    } else if (isActive) {
      bg = AppTheme.primary;
      fg = Colors.white;
    } else {
      bg = const Color(0xFFF1F5F9);
      fg = AppTheme.textMuted;
    }

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AppTheme.primary : (isDone ? AppTheme.accent : AppTheme.border),
              width: 1,
            ),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : Text(
                    '$stepNumber',
                    style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AppTheme.textPrimary : (isDone ? AppTheme.accent : AppTheme.textMuted),
          ),
        ),
      ],
    );
  }

  Widget _stepLine(bool isDone) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: isDone ? AppTheme.accent : AppTheme.border,
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context, AttendanceProvider att) {
    switch (att.currentStep) {
      case AttendanceStep.location:
        return _buildLocationStep(context, att);
      case AttendanceStep.selfie:
        return _buildSelfieStep(context, att);
      case AttendanceStep.confirmation:
        return _buildConfirmationStep(context, att);
    }
  }

  // ==========================================
  // STEP 1: VALIDASI LOKASI GPS
  // ==========================================
  Widget _buildLocationStep(BuildContext context, AttendanceProvider att) {
    final pos = att.currentPosition;
    final loc = att.targetLocation;
    final dist = att.estimatedDistanceMeters;
    final maxRadius = loc?.radiusMeter ?? 100.0;
    final isWithin = att.isWithinRadius;
    final isAccurate = pos != null && pos.accuracy <= 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Langkah 1: Validasi Lokasi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pastikan Anda berada di area apel dan GPS aktif dengan akurasi memadai.',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 18),

        // Error message if any
        if (att.locationError != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.errorBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.errorBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.location_off_rounded, color: AppTheme.error, size: 20),
                    SizedBox(width: 8),
                    Text('Kendala Pembacaan Lokasi GPS', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.error, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(att.locationError!, style: const TextStyle(color: AppTheme.error, fontSize: 12.5, height: 1.4)),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => att.openAppSettings(),
                  icon: const Icon(Icons.settings_rounded, size: 16),
                  label: const Text('Buka Pengaturan Izin Lokasi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.error,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Location Check Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border, width: 1.2),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Target Location Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Titik Apel Target', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isWithin ? AppTheme.successBg : AppTheme.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isWithin ? AppTheme.successBorder : AppTheme.errorBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isWithin ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          size: 13,
                          color: isWithin ? AppTheme.success : AppTheme.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isWithin ? 'DALAM RADIUS' : 'DI LUAR RADIUS',
                          style: TextStyle(
                            color: isWithin ? AppTheme.success : AppTheme.error,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                loc?.namaLokasi ?? 'Lapangan Apel Politeknik Negeri Lampung',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
              ),
              const Divider(height: 24, color: AppTheme.border),

              // Visual Radius Radar Gauge
              _buildDistanceGauge(dist, maxRadius, isWithin),
              const SizedBox(height: 16),

              // Distance & Accuracy Metrics
              _infoRow(
                label: 'Perkiraan Jarak Anda',
                value: dist != null ? '±${dist.toInt()} meter' : 'Menghitung...',
                color: isWithin ? AppTheme.success : AppTheme.error,
                isBold: true,
              ),
              const SizedBox(height: 10),
              _infoRow(
                label: 'Radius Toleransi Maksimal',
                value: '±${maxRadius.toInt()} meter',
              ),
              const SizedBox(height: 10),
              _infoRow(
                label: 'Akurasi GPS Perangkat',
                value: pos != null ? '±${pos.accuracy.toStringAsFixed(1)} meter' : 'Belum terbaca',
                color: isAccurate ? AppTheme.success : AppTheme.warning,
                isBold: isAccurate,
              ),
              if (pos != null) ...[
                const SizedBox(height: 10),
                _infoRow(
                  label: 'Koordinat Anda',
                  value: '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Device Hint (e.g. Precise location on MIUI/Android 12)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.infoBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.infoBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.info),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Catatan: Jika akurasi >100m, pastikan opsi "Gunakan lokasi presisi" (Use precise location) aktif di pengaturan HP Anda.',
                  style: TextStyle(fontSize: 11.5, color: AppTheme.info, height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Refresh Location Button
        OutlinedButton.icon(
          onPressed: att.isGettingLocation ? null : () => att.refreshLocation(),
          icon: att.isGettingLocation
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary))
              : const Icon(Icons.my_location_rounded, size: 18),
          label: Text(att.isGettingLocation ? 'Memperbarui Koordinat GPS...' : 'Perbarui Lokasi GPS'),
        ),
        const SizedBox(height: 10),

        // Next Step Button
        ElevatedButton(
          onPressed: (pos != null && isAccurate)
              ? () => att.goToStep(AttendanceStep.selfie)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            minimumSize: const Size(double.infinity, 48),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('LANJUT KE SWAFOTO (SELFIE)'),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceGauge(double? dist, double maxRadius, bool isWithin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Status Posisi Presensi',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            Text(
              dist != null ? '${dist.toInt()}m / ${maxRadius.toInt()}m' : '-',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isWithin ? AppTheme.success : AppTheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: isWithin ? (dist != null ? (dist / maxRadius).clamp(0.0, 1.0) : 0.0) : 1.0,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(
              isWithin ? AppTheme.accent : AppTheme.error,
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 2: SWAFOTO (SELFIE)
  // ==========================================
  Widget _buildSelfieStep(BuildContext context, AttendanceProvider att) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Langkah 2: Ambil Foto Selfie',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ambil swafoto wajah Anda langsung di tempat apel dengan pencahayaan memadai.',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 18),

        if (att.selfieError != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.errorBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.errorBorder),
            ),
            child: Text(att.selfieError!, style: const TextStyle(color: AppTheme.error, fontSize: 13)),
          ),
          const SizedBox(height: 16),
        ],

        // Camera Preview / Frame Box with Face Alignment Guide
        Container(
          height: 360,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border, width: 1.5),
            boxShadow: AppTheme.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: att.selfieFile != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(att.selfieFile!, fit: BoxFit.cover),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.check_circle_rounded, size: 14, color: AppTheme.accentLight),
                            SizedBox(width: 4),
                            Text('Foto Tersimpan', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CornerBracketPainter(color: AppTheme.accentLight.withOpacity(0.55)),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Face oval guide representation
                          Container(
                            width: 146,
                            height: 186,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: const BorderRadius.all(Radius.elliptical(73, 93)),
                              color: AppTheme.accentLight.withOpacity(0.05),
                              border: Border.all(
                                color: AppTheme.accentLight.withOpacity(0.6),
                                width: 2,
                                strokeAlign: BorderSide.strokeAlignCenter,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.face_retouching_natural_rounded,
                                size: 54,
                                color: Colors.white.withOpacity(0.75),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Posisikan Wajah di Tengah Bingkai',
                            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pastikan pencahayaan cukup & tanpa masker',
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 20),

        if (att.selfieFile == null) ...[
          ElevatedButton.icon(
            onPressed: att.isCapturingSelfie ? null : () => att.takeSelfie(),
            icon: const Icon(Icons.camera_alt_rounded),
            label: Text(att.isCapturingSelfie ? 'Membuka Kamera Depan...' : 'BUKA KAMERA & AMBIL SELFIE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => att.takeSelfie(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Ambil Ulang'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => att.goToStep(AttendanceStep.confirmation),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Gunakan Foto'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // ==========================================
  // STEP 3: KONFIRMASI & KIRIM
  // ==========================================
  Widget _buildConfirmationStep(BuildContext context, AttendanceProvider att) {
    final jadwal = att.targetJadwal;
    final loc = att.targetLocation;
    final pos = att.currentPosition;
    final dist = att.estimatedDistanceMeters;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Langkah 3: Konfirmasi Kehadiran',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pastikan seluruh data presensi sudah sesuai sebelum dikirim ke server.',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 18),

        if (att.submitError != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.errorBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.errorBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline_rounded, color: AppTheme.error, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(att.submitError!, style: const TextStyle(color: AppTheme.error, fontSize: 13)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Summary Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border, width: 1.2),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo + Activity Name Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (att.selfieFile != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(att.selfieFile!, width: 70, height: 90, fit: BoxFit.cover),
                    ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jadwal?.namaKegiatan ?? 'Apel Mahasiswa',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          auth.user?.name ?? 'Mahasiswa Polinela',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.accent),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${auth.user?.npm ?? ''} ${auth.user?.kelas != null ? '• ${auth.user!.kelas}' : ''}'.trim(),
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: AppTheme.border),

              _infoRow(label: 'Waktu Submit (WIB)', value: DateUtilsWib.formatDateTime(DateTime.now()), isBold: true),
              const SizedBox(height: 10),
              _infoRow(label: 'Titik Lokasi Apel', value: loc?.namaLokasi ?? '-'),
              const SizedBox(height: 10),
              _infoRow(label: 'Jarak Terhitung', value: dist != null ? '±${dist.toInt()} meter' : '-'),
              const SizedBox(height: 10),
              _infoRow(label: 'Akurasi GPS', value: pos != null ? '±${pos.accuracy.toStringAsFixed(1)} m' : '-'),
              const SizedBox(height: 10),
              _infoRow(
                label: 'Status Perkiraan',
                value: jadwal != null && jadwal.isLate() ? 'TERLAMBAT' : 'TEPAT WAKTU',
                color: jadwal != null && jadwal.isLate() ? AppTheme.warning : AppTheme.success,
                isBold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Submit Button with double-tap guard
        ElevatedButton(
          onPressed: att.isSubmitting
              ? null
              : () async {
                  final success = await att.submitAttendance();
                  if (success && att.submissionReceipt != null && context.mounted) {
                    // Update home provider
                    Provider.of<HomeProvider>(context, listen: false).loadHomeData();

                    // Open digital receipt
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AttendanceReceiptScreen(attendance: att.submissionReceipt!),
                      ),
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: att.isSubmitting
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                    SizedBox(width: 12),
                    Text('Mengirim Presensi ke Server...'),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.send_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('KIRIM PRESENSI SEKARANG', style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: att.isSubmitting ? null : () => att.goToStep(AttendanceStep.selfie),
          child: const Text('Kembali ke Pengambilan Selfie'),
        ),
      ],
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    Color? color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: color ?? AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;

  _CornerBracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    const pad = 22.0;
    const len = 24.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + len)
        ..lineTo(pad, pad)
        ..lineTo(pad + len, pad),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, pad)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad, pad + len),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - len)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + len, size.height - pad),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CornerBracketPainter oldDelegate) => oldDelegate.color != color;
}
