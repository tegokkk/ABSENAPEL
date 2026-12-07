import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../providers/izin_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'create_izin_screen.dart';

class IzinScreen extends StatefulWidget {
  const IzinScreen({super.key});

  @override
  State<IzinScreen> createState() => _IzinScreenState();
}

class _IzinScreenState extends State<IzinScreen> {
  String _selectedFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<IzinProvider>(context, listen: false).loadIzin();
    });
  }

  void _openCreateIzin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateIzinScreen()),
    ).then((_) {
      if (mounted) {
        Provider.of<IzinProvider>(context, listen: false).loadIzin();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final izinProvider = Provider.of<IzinProvider>(context);
    final rawList = izinProvider.izinList;

    final filteredList = rawList.where((item) {
      if (_selectedFilter == 'ALL') return true;
      return item.status.toUpperCase() == _selectedFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Pengajuan Izin Apel'),
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: () => izinProvider.loadIzin(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Error banner if any
              if (izinProvider.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.errorBorder),
                  ),
                  child: Text(
                    izinProvider.errorMessage!,
                    style: const TextStyle(color: AppTheme.error, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('ALL', 'Semua (${rawList.length})'),
                    const SizedBox(width: 8),
                    _filterChip('PENDING', 'Menunggu'),
                    const SizedBox(width: 8),
                    _filterChip('APPROVED', 'Disetujui'),
                    const SizedBox(width: 8),
                    _filterChip('REJECTED', 'Ditolak'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (izinProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.accent)),
                )
              else if (filteredList.isNotEmpty)
                ...filteredList.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.border),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.accentBorder, width: 0.8),
                                ),
                                child: Text(
                                  item.jenisIzin.toUpperCase(),
                                  style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              StatusBadge(status: item.status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.keterangan,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                          const Divider(height: 20, color: AppTheme.border),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 6),
                              Text(
                                '${DateUtilsWib.formatShortDate(item.tanggalAwal)} - ${DateUtilsWib.formatShortDate(item.tanggalAkhir)}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                              ),
                              const Spacer(),
                              if (item.lampiranUrl != null && item.lampiranUrl!.isNotEmpty)
                                Row(
                                  children: const [
                                    Icon(Icons.attachment_rounded, size: 14, color: AppTheme.accent),
                                    SizedBox(width: 4),
                                    Text(
                                      'Lampiran',
                                      style: TextStyle(fontSize: 11, color: AppTheme.accent, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ))
              else
                EmptyStateWidget(
                  icon: Icons.assignment_turned_in_outlined,
                  title: 'Belum Ada Pengajuan Izin',
                  message: 'Tidak ada data pengajuan izin pada kategori ini. Anda dapat mengajukan izin apel dengan menekan tombol di bawah.',
                  actionText: 'Ajukan Izin Baru',
                  onAction: _openCreateIzin,
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateIzin,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajukan Izin'),
        backgroundColor: AppTheme.accent,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
    );
  }

  Widget _filterChip(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppTheme.primary,
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.border),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textPrimary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = filterKey;
          });
        }
      },
    );
  }
}
