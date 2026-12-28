part of 'providers.dart';

const Logger _appIconLog = Logger('AppIconController');

/// Ícono activo de la app, o `null` si la plataforma no permite cambiarlo.
/// No se persiste aparte: el sistema operativo es la fuente de verdad.
class AppIconController extends AsyncNotifier<AppIcon?> {
  @override
  Future<AppIcon?> build() async {
    AppIconService service = ref.watch(appIconServiceProvider);
    try {
      return await service.isSupported() ? await service.currentIcon() : null;
    } catch (e) {
      _appIconLog.error('build: $e');
      return null;
    }
  }

  Future<void> select(AppIcon icon) async {
    if (state.value == icon) return;
    await ref.read(appIconServiceProvider).setIcon(icon);
    state = AsyncData<AppIcon?>(icon);
  }
}

final AsyncNotifierProvider<AppIconController, AppIcon?>
appIconControllerProvider = AsyncNotifierProvider<AppIconController, AppIcon?>(
  AppIconController.new,
);
