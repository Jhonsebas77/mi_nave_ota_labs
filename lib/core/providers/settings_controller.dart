part of 'providers.dart';

const Logger _settingsLog = Logger('SettingsController');

class SettingsState {
  const SettingsState({required this.notificationsEnabled});
  final bool notificationsEnabled;
}

/// Ajustes de la app, guardados en el dispositivo.
class SettingsController extends AsyncNotifier<SettingsState> {
  static const String notificationsEnabledKey = 'notifications_enabled';

  @override
  Future<SettingsState> build() async {
    String? stored;
    try {
      stored = await ref
          .watch(secureStorageProvider)
          .read(key: notificationsEnabledKey);
    } catch (e) {
      _settingsLog.error('build: $e');
    }
    // Activadas por defecto: solo un "false" guardado las desactiva.
    return SettingsState(notificationsEnabled: stored != 'false');
  }

  Future<void> toggleNotifications(bool enabled) async {
    state = AsyncData<SettingsState>(
      SettingsState(notificationsEnabled: enabled),
    );
    try {
      await ref
          .read(secureStorageProvider)
          .write(key: notificationsEnabledKey, value: '$enabled');
    } catch (e) {
      _settingsLog.error('toggleNotifications($enabled), guardar: $e');
    }
    // Sin conexión no se pueden consultar los documentos: se reprograman en
    // el próximo arranque.
    try {
      await ref
          .read(notificationReconcilerProvider)
          .reconcileAll(now: DateTime.now(), notificationsEnabled: enabled);
    } catch (e) {
      _settingsLog.error('toggleNotifications($enabled), reconciliar: $e');
    }
  }
}

final AsyncNotifierProvider<SettingsController, SettingsState>
settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
      SettingsController.new,
    );
