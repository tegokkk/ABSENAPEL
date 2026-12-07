import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../models/attendance_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/barcode_strip.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/ticket_card.dart';

class AttendanceReceiptScreen extends StatelessWidget {
  final AttendanceModel attendance;

  const AttendanceReceiptScreen({
    super.key,
    required this.attendance,
  });

  void _copyReceiptToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rincian bukti presensi berhasil disalin ke clipboard'),
        backgroundColor: AppTheme.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = Provider.of<AuthProvider>(context, listen: false).user;
    final user = attendance.user ?? authUser;
    final jadwal = attendance.jadwal;
    final isHadir = attendance.isHadir;

    final receiptSummaryText = '''
BUKTI KEHADIRAN APEL DIGITAL
Status: ${attendance.status}
No. Ref: #${attendance.idAbsensi}
Nama: ${user?.name ?? 'Mahasiswa'}
NPM: ${user?.npm ?? '-'}
Kelas: ${user?.kelas ?? '-'}
Kegiatan: ${jadwal?.namaKegiatan ?? 'Apel Mahasiswa'}
Waktu: ${DateUtilsWib.formatFullDate(attendance.jamAbsen)} ${DateUtilsWib.formatTime(attendance.jamAbsen)}
Titik: ${attendance.namaLokasiAktif ?? 'Titik Apel'}
Koordinat: ${attendance.latitude}, ${attendance.longitude}
Jarak: ±${attendance.jarakDariTitik?.toInt() ?? 0}m (Akurasi: ±${attendance.accuracy?.toStringAsFixed(1) ?? 0}m)
Disahkan oleh Smart Attendance Polinela
''';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Bukti Kehadiran Digital'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Tutup',
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Ticket-Style Receipt Container
              TicketContainer(
                notchRadius: 14.0,
                notchPositionFromTop: 140.0,
                child: Column(
                  children: [
                    // Header of receipt
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                      decoration: BoxDecoration(
                        color: isHadir ? AppTheme.successBg : AppTheme.warningBg,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isHadir ? AppTheme.success : AppTheme.warning,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (isHadir ? AppTheme.success : AppTheme.warning).withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.verified_rounded, size: 28, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'SLIP PRESENSI APEL MAHASISWA',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          StatusBadge(status: attendance.status, fontSize: 13),
                        ],
                      ),
                    ),

                    // Perforated Dashed Line between Notches
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: DashedDivider(height: 1.5, color: AppTheme.border, dashWidth: 6, dashSpace: 4),
                    ),

                    // Receipt Body Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Reference Number and Barcode-like visual
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('No. Referensi Presensi', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                                  const SizedBox(height: 2),
                                  Text('#${attendance.idAbsensi}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.background,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.qr_code_rounded, size: 16, color: AppTheme.textSecondary),
                                    SizedBox(width: 4),
                                    Text('TERCATAT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: AppTheme.border),

                          // Student Identity
                          const Text('DATA MAHASISWA',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.5)),
                          const SizedBox(height: 10),
                          _receiptRow('Nama Mahasiswa', user?.name ?? 'Mahasiswa Polinela'),
                          if (user?.npm != null) ...[
                            const SizedBox(height: 8),
                            _receiptRow('NPM', user!.npm!),
                          ],
                          if (user?.kelas != null) ...[
                            const SizedBox(height: 8),
                            _receiptRow('Kelas / Rombel', user!.kelas!),
                          ],
                          const SizedBox(height: 8),
                          _receiptRow('Program Studi', 'Manajemen Informatika'),
                          const Divider(height: 24, color: AppTheme.border),

                          // Event Information
                          const Text('RINCIAN KEGIATAN',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.5)),
                          const SizedBox(height: 10),
                          _receiptRow('Nama Kegiatan', jadwal?.namaKegiatan ?? 'Apel Mahasiswa'),
                          const SizedBox(height: 8),
                          _receiptRow('Tanggal Pelaksanaan', DateUtilsWib.formatFullDate(attendance.jamAbsen)),
                          const SizedBox(height: 8),
                          _receiptRow('Waktu Masuk', DateUtilsWib.formatTime(attendance.jamAbsen)),
                          const Divider(height: 24, color: AppTheme.border),

                          // Geolocation Verification
                          const Text('VALIDASI LOKASI & SENSOR',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.5)),
                          const SizedBox(height: 10),
                          _receiptRow('Titik Apel Dituju', attendance.namaLokasiAktif ?? 'Titik Apel Utama'),
                          const SizedBox(height: 8),
                          _receiptRow(
                            'Koordinat Presensi',
                            '${attendance.latitude.toStringAsFixed(6)}, ${attendance.longitude.toStringAsFixed(6)}',
                          ),
                          if (attendance.jarakDariTitik != null) ...[
                            const SizedBox(height: 8),
                            _receiptRow('Jarak Terhitung', '±${attendance.jarakDariTitik!.toInt()} meter'),
                          ],
                          if (attendance.accuracy != null) ...[
                            const SizedBox(height: 8),
                            _receiptRow('Akurasi GPS', '±${attendance.accuracy!.toStringAsFixed(1)} meter'),
                          ],
                          if (attendance.alamatLokasi != null && attendance.alamatLokasi!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _receiptRow('Alamat Lokasi', attendance.alamatLokasi!),
                          ],
                          const SizedBox(height: 18),
                          const DashedDivider(height: 1, color: AppTheme.border, dashWidth: 4, dashSpace: 4),
                          const SizedBox(height: 16),
                          BarcodeStrip(seedId: attendance.idAbsensi),
                        ],
                      ),
                    ),

                    // Receipt Footer Official Stamp
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.verified_user_rounded, size: 16, color: AppTheme.accent),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Disahkan oleh Server Smart Attendance • Polinela',
                              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyReceiptToClipboard(context, receiptSummaryText),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Salin Rincian'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                      ),
                      child: const Text('SELESAI'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
