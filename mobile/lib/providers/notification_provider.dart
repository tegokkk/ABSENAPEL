import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_item.dart';

class NotificationProvider with ChangeNotifier {
  static const String _keyNotifications = 'persisted_notifications';

  List<NotificationItem> _notifications = [];
  bool _isLoading = false;

  List<NotificationItem> get notifications => _notifications;
  bool get isLoading => _isLoading;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> initNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_keyNotifications);
      if (str != null && str.isNotEmpty) {
        final List list = jsonDecode(str);
        _notifications = list.map((item) => NotificationItem.fromJson(item)).toList();
      } else {
        // Default welcoming & helpful notifications
        _notifications = [
          NotificationItem(
            id: 'n1',
            title: 'Selamat Datang di Smart Attendance',
            message: 'Pastikan GPS dan kamera diaktifkan saat melakukan absensi apel di lapangan.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
            isRead: false,
            type: 'system',
          ),
          NotificationItem(
            id: 'n2',
            title: 'Pengingat Jadwal Apel',
            message: 'Absensi apel pagi dibuka sesuai jadwal yang tertera pada kartu beranda.',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            isRead: false,
            type: 'jadwal',
          ),
        ];
        await _save();
      }
    } catch (_) {
      // Ignored
    }

    _isLoading = false;
    notifyListeners();
  }

  void addNotification(NotificationItem item) {
    _notifications.insert(0, item);
    _save();
    notifyListeners();
  }

  void markAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _save();
      notifyListeners();
    }
  }

  void markAllAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _save();
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _notifications.map((n) => n.toJson()).toList();
      await prefs.setString(_keyNotifications, jsonEncode(data));
    } catch (_) {}
  }
}

