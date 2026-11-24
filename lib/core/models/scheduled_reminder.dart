part of 'models.dart';

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.fireAt,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime fireAt;
  final String title;
  final String body;
}
