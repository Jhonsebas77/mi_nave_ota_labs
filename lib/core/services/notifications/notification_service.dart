part of '../services.dart';

abstract class NotificationService {
  Future<void> init();
  Future<bool> requestPermissions();
  Future<void> scheduleAt(ScheduledReminder reminder);
  Future<void> cancel(int id);
  Future<void> cancelAll();
}
