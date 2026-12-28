part of 'utils.dart';

/// Kilometraje dentro de una categoría: "Revisión 10.000 km",
/// "Mantenimiento 5000Kms", "Revisión 20 000 km + aceite".
final RegExp _revisionKmPattern = RegExp(
  r'(\d{1,3}(?:[.,\s]\d{3})+|\d+)\s*km',
  caseSensitive: false,
);

/// Categoría con la que se registra una revisión del plan. Es también lo que
/// [calculateServicePlan] busca en el historial para darla por hecha.
String serviceRevisionCategory(ServiceRevision revision) =>
    'Revisión ${integerFormat.format(revision.km)} km';

/// Sin una de estas palabras, un kilometraje en la categoría no es una
/// revisión del plan (p. ej. "Llantas 40.000 km").
final RegExp _revisionWordPattern = RegExp(
  'revisi[oó]n|mantenimiento|servicio',
  caseSensitive: false,
);

int? _revisionKmOf(MaintenanceRecord record) {
  if (!_revisionWordPattern.hasMatch(record.category)) return null;
  String? digits = _revisionKmPattern.firstMatch(record.category)?.group(1);
  if (digits == null) return null;
  return int.tryParse(digits.replaceAll(RegExp(r'[.,\s]'), ''));
}

/// Cruza el [plan] (ordenado por km) con el historial. Una revisión está
/// hecha si la categoría de algún registro la nombra con su kilometraje; la
/// siguiente es la primera después de la última hecha.
ServicePlanProgress calculateServicePlan({
  required List<ServiceRevision> plan,
  required List<MaintenanceRecord> records,
  required int currentOdometer,
}) {
  Map<int, MaintenanceRecord> recordsByKm = <int, MaintenanceRecord>{};
  for (MaintenanceRecord record in records) {
    int? km = _revisionKmOf(record);
    if (km != null) recordsByKm.putIfAbsent(km, () => record);
  }

  int nextIndex =
      plan.lastIndexWhere(
        (ServiceRevision r) => recordsByKm.containsKey(r.km),
      ) +
      1;

  return ServicePlanProgress(
    currentOdometer: currentOdometer,
    revisions: <ServiceRevisionStatus>[
      for (int i = 0; i < plan.length; i++)
        ServiceRevisionStatus(
          revision: plan[i],
          record: recordsByKm[plan[i].km],
          state: recordsByKm.containsKey(plan[i].km)
              ? ServiceRevisionState.done
              : i < nextIndex
              ? ServiceRevisionState.skipped
              : i == nextIndex
              ? ServiceRevisionState.next
              : ServiceRevisionState.upcoming,
        ),
    ],
  );
}
