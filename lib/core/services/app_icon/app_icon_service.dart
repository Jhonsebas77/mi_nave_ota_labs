part of '../services.dart';

final Provider<AppIconService> appIconServiceProvider =
    Provider<AppIconService>((Ref ref) => const AppIconService());

/// Cambia el ícono de la app instalada entre los que vienen en el binario
/// (ver [AppIcon]). El lado nativo está en `AppIconSwitcher.kt` y
/// `AppDelegate.swift`.
class AppIconService {
  const AppIconService();

  @visibleForTesting
  static const MethodChannel channel = MethodChannel('auto_log/app_icon');

  /// `false` en web y en cualquier plataforma sin el canal nativo.
  Future<bool> isSupported() async {
    if (kIsWeb) return false;
    try {
      return await channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<AppIcon> currentIcon() async =>
      AppIcon.fromId(await channel.invokeMethod<String>('currentIcon'));

  /// Lanza [PlatformException] si el sistema rechaza el cambio.
  Future<void> setIcon(AppIcon icon) =>
      channel.invokeMethod<void>('setIcon', <String, Object?>{'id': icon.id});
}
