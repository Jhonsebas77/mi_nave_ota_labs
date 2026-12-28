part of 'constants.dart';

/// Plan de revisiones del Kia K3 según la tabla de Metrokia Service Club
/// (precios "desde", IVA incluido, consultados en diciembre de 2026).
///
/// La tabla publicada empieza en 10.000 km y no trae 60.000, 70.000 ni
/// 90.000 km: van sin precio para no saltarlas en el plan. La de 5.000 km
/// tampoco está en la tabla ni en el manual: es una recomendación extra del
/// concesionario, sin costo, en la que solo revisan niveles.
const List<ServiceRevision> kKiaK3ServicePlan = <ServiceRevision>[
  ServiceRevision(km: 5000, price: 0, changesOil: false),
  ServiceRevision(km: 10000, price: 1163000),
  ServiceRevision(km: 20000, price: 1163000),
  ServiceRevision(km: 30000, price: 1163000),
  ServiceRevision(km: 40000, price: 1365000),
  ServiceRevision(km: 50000, price: 1395000),
  ServiceRevision(km: 60000),
  ServiceRevision(km: 70000),
  ServiceRevision(km: 80000, price: 1365000),
  ServiceRevision(km: 90000),
  ServiceRevision(km: 100000, price: 1395000),
];

/// Intervalo de aceite del Kia K3: se cambia en cada revisión del plan desde
/// la de 10.000 km.
const int kKiaK3OilChangeIntervalKm = 10000;

/// Plan que aplica al vehículo, o `null` si no hay uno cargado para ese
/// modelo. Marca y modelo son texto libre, por eso no se comparan exactos.
List<ServiceRevision>? servicePlanFor({
  required String brand,
  required String model,
}) {
  bool isKiaK3 =
      brand.toLowerCase().contains('kia') &&
      RegExp(r'\bk3\b', caseSensitive: false).hasMatch(model);
  return isKiaK3 ? kKiaK3ServicePlan : null;
}
