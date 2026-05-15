import 'package:intl/intl.dart';

class Activity {
  String id;
  final String type;
  final String title;
  final String description;
  final DateTime date;
  final String user;
  final String color;

  Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.date,
    required this.user,
    required this.color,
  });

  // Detaylı zaman formatı
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Şimdi';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dk önce';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} sa önce';
    } else if (difference.inDays == 1) {
      return 'Dün ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} gün önce';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }

  // Sadece tarih için
  String get formattedDate {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Sadece saat için
  String get formattedHour {
    return DateFormat('HH:mm').format(date);
  }
}