part of 'utils.dart';

class LifespanStatus {
  const LifespanStatus({
    required this.category,
    required this.progress,
    required this.lastServiceOdometer,
    required this.remainingKm,
    required this.intervalKm,
  });
  final MaintenanceLifespanCategory category;
  final double progress;
  final int lastServiceOdometer;

  /// Km que faltan para cumplir el intervalo; negativo si ya se pasó.
  final int remainingKm;

  /// Cada cuántos km toca el servicio.
  final int intervalKm;
}

MaintenanceLifespanCategory? _categoryForRecord(MaintenanceRecord record) {
  String categoryLower = record.category.toLowerCase();
  for (MapEntry<MaintenanceLifespanCategory, List<String>> entry
      in kLifespanCategoryKeywords.entries) {
    for (String keyword in entry.value) {
      if (categoryLower.contains(keyword)) return entry.key;
    }
  }
  return null;
}

/// Calcula el progreso de vida útil (Aceite/Llantas/Frenos) del vehículo:
/// busca el registro más reciente que matchee cada categoría por palabra
/// clave y compara contra el Odómetro actual.
///
/// Con el [plan] del concesionario, sus revisiones con cambio de aceite
/// también reinician el aceite. [oilIntervalKm] es el intervalo del modelo.
List<LifespanStatus> calculateLifespans({
  required List<MaintenanceRecord> records,
  required int currentOdometer,
  List<ServiceRevision> plan = const <ServiceRevision>[],
  int oilIntervalKm = kOilChangeIntervalKm,
}) {
  // Una sola pasada: la categoría de cada registro se resuelve una vez (y
  // no una vez por categoría), guardando el mayor odómetro de cada una.
  Map<MaintenanceLifespanCategory, int> lastOdometers =
      <MaintenanceLifespanCategory, int>{};
  Set<int> oilRevisionKms = <int>{
    for (ServiceRevision r in plan)
      if (r.changesOil) r.km,
  };
  for (MaintenanceRecord record in records) {
    MaintenanceLifespanCategory? category = _categoryForRecord(record);
    // Una revisión puede contar para dos: "Revisión 30.000 km + frenos".
    for (MaintenanceLifespanCategory c in <MaintenanceLifespanCategory>{
      ?category,
      if (oilRevisionKms.contains(_revisionKmOf(record)))
        MaintenanceLifespanCategory.oil,
    }) {
      if (record.odometer > (lastOdometers[c] ?? 0)) {
        lastOdometers[c] = record.odometer;
      }
    }
  }

  return <LifespanStatus>[
    for (MaintenanceLifespanCategory category
        in MaintenanceLifespanCategory.values)
      _lifespanFor(
        category,
        lastOdometers[category] ?? 0,
        currentOdometer,
        category == MaintenanceLifespanCategory.oil
            ? oilIntervalKm
            : intervalKmFor(category),
      ),
  ];
}

LifespanStatus _lifespanFor(
  MaintenanceLifespanCategory category,
  int lastOdometer,
  int currentOdometer,
  int interval,
) {
  double progress = interval == 0
      ? 0.0
      : (currentOdometer - lastOdometer) / interval;
  return LifespanStatus(
    category: category,
    progress: progress,
    lastServiceOdometer: lastOdometer,
    remainingKm: lastOdometer + interval - currentOdometer,
    intervalKm: interval,
  );
}
