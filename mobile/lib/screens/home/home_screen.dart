import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../models/attendance_model.dart';
import '../../models/jadwal_model.dart';
import '../../models/lokasi_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pulse_dot.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/user_avatar.dart';
import '../attendance/attendance_flow_screen.dart';
import '../attendance/attendance_receipt_screen.dart';
import '../izin/create_izin_screen.dart';
import '../notifications/notification_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onSwitchTab;

  const HomeScreen({super.key, this.onSwitchTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeProvider>(context, listen: false).loadHomeData();
      Provider.of<NotificationProvider>(context, listen: false).initNotifications();
    });
  }

  void _startAttendanceFlow(JadwalModel jadwal, LokasiModel location) {
    final attProvider = Provider.of<AttendanceProvider>(context, listen: false);
    attProvider.initFlow(jadwal, location);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AttendanceFlowScreen()),
    ).then((_) {
      if (mounted) {
        Provider.of<HomeProvider>(context, listen: false).loadHomeData();
      }
    });
  }

  void _openReceipt(AttendanceModel record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttendanceReceiptScreen(attendance: record),
      ),
    );
  }

  void _showLocationDetailsModal(LokasiModel? loc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.location_on_rounded, color: AppTheme.accent, size: 22),
                ),
                const SizedBox(width: 10),
                const Text('Titik Lokasi Presensi Apel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 16),
            if (loc != null) ...[
              Text(
                loc.namaLokasi,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Koordinat: ${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.accentBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.radar_rounded, size: 18, color: AppTheme.accent),
                    const SizedBox(width: 8),
                    Text(
                      'Radius Maksimal Validasi: ±${loc.radiusMeter.toInt()} meter',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const Text(
                'Belum ada lokasi aktif yang ditetapkan admin.',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final home = Provider.of<HomeProvider>(context);
    final notif = Provider.of<NotificationProvider>(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        toolbarHeight: 70,
        title: Row(
          children: [
            UserAvatar(
              name: user?.name ?? 'Mahasiswa',
              profilePicture: user?.profilePicture,
              size: 44,
              borderRadius: 14,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    user?.name ?? 'Mahasiswa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (user?.npm != null)
                        Text(
                          user!.npm!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (user?.kelas != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accentBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.accentBorder, width: 0.8),
                          ),
                          child: Text(
                            user!.kelas!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary, size: 24),
                  tooltip: 'Pemberitahuan',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationScreen()),
                    );
                  },
                ),
                if (notif.unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppTheme.error,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${notif.unreadCount}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: () => home.loadHomeData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date & WIB Indicator Strip
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 13.5, color: AppTheme.accent),
                        const SizedBox(width: 6),
                        Text(
                          DateUtilsWib.formatFullDate(DateTime.now()),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Text(
                        'Zona WIB',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.textMuted),
                      ),
                    ),
                  ],
                ),
              ),

              // Error Banner with Retry
              if (home.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.errorBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppTheme.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          home.errorMessage!,
                          style: const TextStyle(color: AppTheme.error, fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton(
                        onPressed: () => home.loadHomeData(),
                        child: const Text('Coba Lagi', style: TextStyle(color: AppTheme.error, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // HERO CARD: APEL HARI INI
              _buildTodayApelHeroCard(home),
              const SizedBox(height: 18),

              // QUICK ACTION SHORTCUTS
              _buildQuickActionsRow(home),
              const SizedBox(height: 22),

              // UPCOMING SCHEDULES
              _buildUpcomingSchedulesSection(home),
              const SizedBox(height: 22),

              // RECENT ATTENDANCE STATUS
              _buildRecentAttendanceSection(home),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HERO CARD: APEL HARI INI (Dark Slate + Emerald Accent)
  // ==========================================
  Widget _buildTodayApelHeroCard(HomeProvider home) {
    if (home.isLoading) {
      return Container(
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppTheme.heroShadow,
        ),
        child: Center(
          child: Column(
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.accentLight),
              ),
              const SizedBox(height: 14),
              Text(
                'Memuat jadwal apel hari ini...',
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final active = home.activeJadwal;
    final location = home.activeLocation;
    final todayAttendance = home.todayAttendance;

    if (active == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.border, width: 1.2),
          boxShadow: AppTheme.cardShadow,
        ),
        padding: const EdgeInsets.all(16),
        child: const EmptyStateWidget(
          icon: Icons.event_available_rounded,
          title: 'Tidak Ada Apel Berlangsung Saat Ini',
          message: 'Tidak ada sesi apel yang sedang aktif. Pantau jadwal berikutnya atau riwayat kehadiran Anda.',
        ),
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B1120), AppTheme.primary, Color(0xFF172554)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.heroShadow,
      ),
      child: Stack(
        children: [
          // Decorative subtle emerald glow circle in top-right
          Positioned(
            top: -36,
            right: -36,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentLight.withOpacity(0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Status Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: const [
                          PulseDot(color: AppTheme.accentLight, size: 8),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'APEL BERLANGSUNG',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accentLight,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      status: todayAttendance != null ? todayAttendance.status : 'BELUM_ABSEN',
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text(
                  active.namaKegiatan,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),

                // Frosted Glass Time & Location Details
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.access_time_filled_rounded, size: 16, color: AppTheme.accentLight),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${DateUtilsWib.formatTime(active.waktuMulai).replaceAll(' WIB', '')} - ${DateUtilsWib.formatTime(active.waktuSelesai)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (active.isLate() && todayAttendance == null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: AppTheme.warning.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppTheme.warning.withOpacity(0.5)),
                              ),
                              child: const Text(
                                'Batas Terlampaui',
                                style: TextStyle(fontSize: 10, color: Color(0xFFFDE68A), fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFF93C5FD)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              location != null && location.isActive
                                  ? '${location.namaLokasi} (Radius ±${location.radiusMeter.toInt()}m)'
                                  : 'Lokasi belum diset aktif oleh admin',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.85),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Primary Action Button or Completion Card
                if (todayAttendance != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: todayAttendance.isHadir
                          ? AppTheme.accent.withOpacity(0.22)
                          : AppTheme.warning.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: todayAttendance.isHadir
                            ? AppTheme.accentLight.withOpacity(0.45)
                            : AppTheme.warningBorder.withOpacity(0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            todayAttendance.isHadir ? Icons.check_circle_rounded : Icons.alarm_on_rounded,
                            color: todayAttendance.isHadir ? AppTheme.success : AppTheme.warning,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                todayAttendance.isHadir
                                    ? 'Presensi Berhasil (Tepat Waktu)'
                                    : 'Presensi Tercatat Terlambat',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Masuk pukul ${DateUtilsWib.formatTime(todayAttendance.jamAbsen)}',
                                style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.8)),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _openReceipt(todayAttendance),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primary,
                            elevation: 0,
                            minimumSize: const Size(64, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Bukti', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  ElevatedButton(
                    onPressed: location != null && location.isActive
                        ? () => _startAttendanceFlow(active, location)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentLight,
                      foregroundColor: const Color(0xFF06281E),
                      disabledBackgroundColor: Colors.white24,
                      disabledForegroundColor: Colors.white54,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 4,
                      shadowColor: AppTheme.accentLight.withOpacity(0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.camera_alt_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'ABSEN SEKARANG',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // QUICK ACTIONS ROW
  // ==========================================
  Widget _buildQuickActionsRow(HomeProvider home) {
    return Row(
      children: [
        Expanded(
          child: _quickActionTile(
            icon: Icons.history_rounded,
            label: 'Riwayat',
            color: AppTheme.primaryNavy,
            bgColor: const Color(0xFFEFF6FF),
            onTap: () {
              if (widget.onSwitchTab != null) {
                widget.onSwitchTab!(1);
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _quickActionTile(
            icon: Icons.assignment_add,
            label: 'Ajukan Izin',
            color: AppTheme.accent,
            bgColor: AppTheme.accentBg,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateIzinScreen()),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _quickActionTile(
            icon: Icons.my_location_rounded,
            label: 'Titik Lokasi',
            color: AppTheme.info,
            bgColor: AppTheme.infoBg,
            onTap: () => _showLocationDetailsModal(home.activeLocation),
          ),
        ),
      ],
    );
  }

  Widget _quickActionTile({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // JADWAL BERIKUTNYA
  // ==========================================
  Widget _buildUpcomingSchedulesSection(HomeProvider home) {
    final next = home.nextJadwal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jadwal Berikutnya',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),
        if (next != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.infoBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.infoBorder),
                  ),
                  child: const Icon(Icons.event_note_rounded, color: AppTheme.info, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next.namaKegiatan,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateUtilsWib.formatFullDate(next.waktuMulai)} • ${DateUtilsWib.formatTime(next.waktuMulai).replaceAll(' WIB', '')} - ${DateUtilsWib.formatTime(next.waktuSelesai)}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    'Mendatang',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.calendar_today_outlined, size: 20, color: AppTheme.textMuted),
                SizedBox(width: 12),
                Text(
                  'Belum ada jadwal apel mendatang terdaftar',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ==========================================
  // STATUS PRESENSI TERAKHIR
  // ==========================================
  Widget _buildRecentAttendanceSection(HomeProvider home) {
    final recent = home.recentAttendance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Presensi Terakhir',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),
        if (recent != null)
          InkWell(
            onTap: () => _openReceipt(recent),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: recent.isHadir ? AppTheme.successBg : AppTheme.warningBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: recent.isHadir ? AppTheme.successBorder : AppTheme.warningBorder,
                      ),
                    ),
                    child: Icon(
                      recent.isHadir ? Icons.check_circle_rounded : Icons.alarm_rounded,
                      color: recent.isHadir ? AppTheme.success : AppTheme.warning,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recent.jadwal?.namaKegiatan ?? 'Apel Mahasiswa',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${DateUtilsWib.formatShortDate(recent.jamAbsen)} • ${DateUtilsWib.formatTime(recent.jamAbsen)}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: recent.status),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.textMuted),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.history_toggle_off_rounded, size: 20, color: AppTheme.textMuted),
                SizedBox(width: 12),
                Text(
                  'Belum ada catatan presensi sebelumnya',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
