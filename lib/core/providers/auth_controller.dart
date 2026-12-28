part of 'providers.dart';

class AuthState {
  const AuthState({required this.status, this.user, this.errorMessage});

  /// [errorMessage]: aviso con la sesión todavía abierta (ej. sin internet
  /// para renovar el token).
  factory AuthState.authenticated(AppUser user, {String? errorMessage}) =>
      AuthState(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: errorMessage,
      );

  /// Sesión cerrada porque no se pudo validar en vez de un logout explícito
  /// del usuario — `errorMessage` se muestra una sola vez, vía snackbar, en
  /// `AuthGate`.
  factory AuthState.unauthenticatedWithError(String errorMessage) =>
      AuthState(status: AuthStatus.unauthenticated, errorMessage: errorMessage);

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  static const AuthState unknown = AuthState(status: AuthStatus.unknown);
  static const AuthState unauthenticated = AuthState(
    status: AuthStatus.unauthenticated,
  );

  /// Igualdad estructural (`status`, `user.id` y `errorMessage`): evita que
  /// Riverpod notifique un rebuild cuando el listener de Supabase reemite el
  /// mismo estado que ya teníamos (ver `_handleAuthStateChange`).
  /// Incluir `errorMessage` hace que un mismo error repetido (GoTrue reintenta
  /// cada pocos segundos) se avise una sola vez. Quien solo necesite el
  /// usuario debe usar `select` para no reaccionar a los avisos.
  @override
  bool operator ==(Object other) =>
      other is AuthState &&
      status == other.status &&
      user?.id == other.user?.id &&
      errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(status, user?.id, errorMessage);
}

/// Login contra Supabase Auth. La sesión la persiste `supabase_flutter` con
/// su storage local propio (no hace falta un SessionStore propio); este
/// controller solo traduce el estado de Supabase a [AuthState] y mapea el
/// `User` de Supabase a nuestro [AppUser].
///
/// Nota: los tipos de `supabase_flutter` se usan con el prefijo `sb.` porque
/// el paquete define su propia clase `AuthState`, que choca con la de arriba.
class AuthController extends Notifier<AuthState> {
  static const Logger _log = Logger('AuthController');

  sb.GoTrueClient get _auth => sb.Supabase.instance.client.auth;

  @override
  AuthState build() {
    // `onAuthStateChange` está respaldado por un BehaviorSubject (rxdart):
    // al suscribirnos reemite el último evento — puede llegar antes de que
    // build() siquiera retorne. Por eso NO se usa un campo `late final`
    // (queda "muerto": nunca se lee salvo al disponer, y entonces sí
    // dispara ese replay en mitad de lo que sea que esté construyéndose en
    // ese momento) — se suscribe explícitamente aquí, cancelando al
    // disponer el provider.
    StreamSubscription<sb.AuthState> subscription = _auth.onAuthStateChange
        .listen(_handleAuthStateChange, onError: _handleAuthStateError);
    ref.onDispose(subscription.cancel);

    sb.Session? session = _auth.currentSession;
    if (session != null) {
      unawaited(_afterAuthenticated());
      return AuthState.authenticated(_toAppUser(session.user));
    }
    return AuthState.unauthenticated;
  }

  /// El BehaviorSubject de `onAuthStateChange` puede reemitir el evento
  /// actual de forma síncrona apenas nos suscribimos en `build()` — si eso
  /// pasara mientras build() de este u otro provider/widget sigue en curso,
  /// escribir `state` en el acto revienta con
  /// "setState() or markNeedsBuild() called during build". Se difiere a un
  /// microtask para que la escritura ocurra siempre fuera de cualquier fase
  /// de build. El `==` de [AuthState] evita rebuilds redundantes si el
  /// evento reemitido no cambia nada.
  void _handleAuthStateChange(sb.AuthState data) {
    Future<void>.microtask(() {
      sb.Session? session = data.session;
      state = session == null
          ? AuthState.unauthenticated
          : AuthState.authenticated(_toAppUser(session.user));
    });
  }

  /// GoTrue emite un error por este stream cuando no puede renovar el token.
  ///
  /// Si es por falta de conexión ([sb.AuthRetryableFetchException]), GoTrue
  /// conserva la sesión y sigue reintentando: acá también se conserva y solo
  /// se avisa (una vez, vía `AuthGate`). Al recuperar la conexión llega un
  /// `tokenRefreshed` que limpia el aviso. Un refresh token inválido no pasa
  /// por acá: GoTrue cierra la sesión y emite `signedOut`.
  ///
  /// Con cualquier otro error la sesión no se puede verificar: se cierra.
  void _handleAuthStateError(Object error, StackTrace stackTrace) {
    _log.error('onAuthStateChange error: $error');
    Future<void>.microtask(() async {
      sb.Session? session = _auth.currentSession;
      if (error is sb.AuthRetryableFetchException && session != null) {
        state = AuthState.authenticated(
          _toAppUser(session.user),
          errorMessage:
              'Sin conexión: no pudimos renovar tu sesión. '
              'Lo intentaremos de nuevo.',
        );
        return;
      }
      state = AuthState.unauthenticatedWithError(_authErrorMessage(error));
      try {
        // Ya se marcó el estado local como no autenticado arriba; este
        // signOut solo intenta avisarle a Supabase.
        await _signOut();
      } catch (_) {
        // No hay nada más que hacer: lo local ya quedó limpio.
      }
    });
  }

  String _authErrorMessage(Object error) =>
      error is sb.AuthRetryableFetchException
      ? 'No se pudo validar tu sesión por falta de conexión. '
            'Inicia sesión de nuevo cuando tengas internet.'
      : 'Tu sesión expiró o no se pudo validar. Inicia sesión de nuevo.';

  AppUser _toAppUser(sb.User user) => AppUser(
    id: user.id,
    email: user.email ?? '',
    fullName:
        (user.userMetadata?['full_name'] as String?) ??
        (user.email?.split('@').first ?? user.id),
    createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
  );

  /// Pide permiso de notificaciones (una vez, en contexto tras el primer
  /// login/restauración exitosa) y reconcilia los recordatorios pendientes.
  ///
  /// A propósito NO dispara acá una carga explícita de `vehiclesProvider`:
  /// `VehiclesNotifier.build()` ya hace `ref.watch(authControllerProvider)`,
  /// así que se recarga solo en cuanto cambia el estado de auth — intentar
  /// leerlo desde este controller (que es justo de quien depende) revienta
  /// con `CircularDependencyError`, sin importar si el `read` se hace en el
  /// acto o diferido a un microtask/Future. El primer consumidor real
  /// (el dashboard, vía `ref.watch(vehiclesProvider)`) es quien dispara el
  /// fetch, ya con el `userId` correcto porque a esa altura el estado de
  /// auth ya está resuelto.
  ///
  /// Nunca lanza: la sesión ya es válida, y un fallo acá (ej. sin internet)
  /// no debe reportarse como un error de login.
  Future<void> _afterAuthenticated() async {
    try {
      await ref.read(notificationServiceProvider).requestPermissions();
      SettingsState settings = await ref.read(
        settingsControllerProvider.future,
      );
      // Pudo cerrarse la sesión mientras se pedía el permiso.
      if (!ref.mounted || _auth.currentSession == null) return;
      await ref
          .read(notificationReconcilerProvider)
          .reconcileAll(
            now: DateTime.now(),
            notificationsEnabled: settings.notificationsEnabled,
          );
    } catch (e) {
      _log.error('_afterAuthenticated: $e');
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Ingresa correo y contraseña.';
    }
    // Freno de UX (ver LoginThrottleState): mientras dure la espera no se
    // llama a Supabase.
    LoginThrottleController throttle = ref.read(loginThrottleProvider.notifier);
    Duration remaining = ref
        .read(loginThrottleProvider)
        .remaining(DateTime.now());
    if (remaining > Duration.zero) return loginCooldownMessage(remaining);
    try {
      sb.AuthResponse response = await _auth.signInWithPassword(
        email: hardcodedEmail.trim(),
        password: password,
      );
      sb.User? user = response.user;
      if (user == null) return 'No fue posible iniciar sesión.';
      throttle.reset();
      state = AuthState.authenticated(_toAppUser(user));
      await _afterAuthenticated();
      return null;
    } on sb.AuthException catch (e) {
      // Supabase rechazó por exceso de intentos (rate limit de GoTrue).
      if (e.statusCode == '429' || e.code == 'over_request_rate_limit') {
        _log.error('login: rate limited (${e.code})');
        DateTime now = DateTime.now();
        throttle.registerRateLimited(now);
        return loginCooldownMessage(
          ref.read(loginThrottleProvider).remaining(now),
        );
      }
      if (e.statusCode == '400') {
        // Solo cuentan los fallos de credenciales: un error de red no es un
        // intento de adivinar la contraseña.
        DateTime now = DateTime.now();
        throttle.registerFailure(now);
        Duration cooldown = ref.read(loginThrottleProvider).remaining(now);
        return cooldown > Duration.zero
            ? 'Correo o contraseña incorrectos. '
                  '${loginCooldownMessage(cooldown)}'
            : 'Correo o contraseña incorrectos.';
      }
      _log.error('login: ${e.message}');
      return 'Lo sentimos, hubo un error.';
    } catch (e) {
      _log.error('login: $e');
      return 'Lo sentimos, hubo un error.';
    }
  }

  Future<void> logout() async {
    await _signOut();
    state = AuthState.unauthenticated;
  }

  /// Cierra la sesión y cancela los recordatorios, para que no sigan
  /// llegando los de una cuenta que ya salió. Se cancelan aunque falle el
  /// aviso a Supabase: la sesión local queda cerrada igual.
  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } finally {
      try {
        await ref
            .read(notificationReconcilerProvider)
            .reconcileAll(now: DateTime.now(), notificationsEnabled: false);
      } catch (e) {
        _log.error('_signOut, cancelar recordatorios: $e');
      }
    }
  }
}

final NotifierProvider<AuthController, AuthState> authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
