import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/empty_state.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedCategory = 'ALL';

  @override
  Widget build(BuildContext context) {
    final notifProvider = Provider.of<NotificationProvider>(context);
    final rawList = notifProvider.notifications;

    final filteredList = rawList.where((item) {
      if (_selectedCategory == 'ALL') return true;
      return item.type.toUpperCase() == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Pemberitahuan'),
        actions: [
          if (notifProvider.unreadCount > 0)
            TextButton(
              onPressed: () => notifProvider.markAllAsRead(),
              child: const Text('Tandai Semua Dibaca', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _categoryChip('ALL', 'Semua (${rawList.length})'),
                  const SizedBox(width: 8),
                  _categoryChip('JADWAL', 'Jadwal Apel'),
                  const SizedBox(width: 8),
                  _categoryChip('IZIN', 'Pengajuan Izin'),
                  const SizedBox(width: 8),
                  _categoryChip('SISTEM', 'Sistem & Info'),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),

          // Notification List
          Expanded(
            child: filteredList.isNotEmpty
                ? ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: filteredList.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      final isRead = item.isRead;

                      return Container(
                        decoration: BoxDecoration(
                          color: isRead ? Colors.white : AppTheme.accentBg.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isRead ? AppTheme.border : AppTheme.accentBorder,
                            width: 1,
                          ),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => notifProvider.markAsRead(item.id),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isRead ? AppTheme.background : AppTheme.accentBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isRead ? AppTheme.border : AppTheme.accentBorder,
                                    ),
                                  ),
                                  child: Icon(
                                    item.type.toLowerCase() == 'jadwal'
                                        ? Icons.campaign_rounded
                                        : item.type.toLowerCase() == 'izin'
                                            ? Icons.assignment_rounded
                                            : Icons.notifications_rounded,
                                    color: isRead ? AppTheme.textSecondary : AppTheme.accent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                                color: AppTheme.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (!isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppTheme.accent,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.message,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time_rounded, size: 12, color: AppTheme.textMuted),
                                          const SizedBox(width: 4),
                                          Text(
                                            DateUtilsWib.formatDateTime(item.timestamp),
                                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : const EmptyStateWidget(
                    icon: Icons.notifications_none_rounded,
                    title: 'Tidak Ada Pemberitahuan',
                    message: 'Kotak pemberitahuan Anda kosong saat ini. Pengumuman apel dan info izin akan muncul di sini.',
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String categoryKey, String label) {
    final isSelected = _selectedCategory == categoryKey;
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
            _selectedCategory = categoryKey;
          });
        }
      },
    );
  }
}
