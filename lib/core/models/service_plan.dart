part of 'models.dart';

/// Una revisión del plan de mantenimiento del concesionario.
class ServiceRevision {
  const ServiceRevision({required this.km, this.price, this.changesOil = true});

  /// Kilometraje al que toca la revisión.
  final int km;

  /// Precio de referencia en COP con IVA. `0` = sin costo; `null` = el
  /// concesionario no publica precio para esta revisión.
  final int? price;

  /// Si incluye cambio de aceite y, por tanto, reinicia su vida útil.
  final bool changesOil;
}

enum ServiceRevisionState {
  /// Hay un registro de esta revisión en el historial.
  done,

  /// No tiene registro, pero ya se hizo una revisión posterior.
  skipped,

  /// La siguiente por hacer (puede estar vencida).
  next,

  /// Posterior a la siguiente.
  upcoming,
}

class ServiceRevisionStatus {
  const ServiceRevisionStatus({
    required this.revision,
    required this.state,
    this.record,
  });

  final ServiceRevision revision;
  final ServiceRevisionState state;

  /// Registro del historial que la cumplió, solo si está hecha.
  final MaintenanceRecord? record;
}

/// Plan de revisiones cruzado con el historial y el odómetro del vehículo.
class ServicePlanProgress {
  const ServicePlanProgress({
    required this.revisions,
    required this.currentOdometer,
  });

  final List<ServiceRevisionStatus> revisions;
  final int currentOdometer;

  /// `null` cuando ya se hizo la última revisión del plan.
  ServiceRevision? get next {
    for (ServiceRevisionStatus s in revisions) {
      if (s.state == ServiceRevisionState.next) return s.revision;
    }
    return null;
  }
}
